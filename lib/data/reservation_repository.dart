import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/jerusalem_time.dart';
import '../domain/loan_rules.dart';
import '../domain/pricing_rules.dart';
import '../domain/reservation_rules.dart';
import '../models/app_user.dart';
import '../models/catalog.dart';
import '../models/enums.dart';
import '../models/item_component.dart';
import '../models/payment_plan.dart';
import '../models/reservation.dart';

/// Rule violations the UI shows, in the chosen language.
enum ReservationError {
  unitNotFound,
  reservationNotFound,
  notReserved,
  notActive,
  expired,
  noUnitFree,
  maxOpen,
  hasOverdue,
  startInPast,
  startTooFar,
  noDays,
  noPrice,
  badInstallments,
  paymentNotRecorded,
  wrongModel,
  unitBusy,
  unitUnavailable,
  cannotCancel,
  reportWindowClosed,
  alreadyReported,
}

class ReservationException implements Exception {
  ReservationException(this.error, {this.message = ''});

  final ReservationError error;

  /// English text, for logs only.
  final String message;

  @override
  String toString() => message.isEmpty ? error.name : message;
}

/// What the staff member sees after a return.
class ReturnResult {
  const ReturnResult({required this.outcome, required this.settlement});

  final ReturnOutcome outcome;
  final DepositSettlement settlement;
}

/// F4 to F7: bookings, handover, return and payments in Firestore.
/// Every change that touches both a reservation and its unit runs in one
/// transaction, so two students cannot take the same days (NFR-12).
class ReservationRepository {
  ReservationRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  final Set<String> _expiring = {};

  CollectionReference<Map<String, dynamic>> get _reservations =>
      _db.collection('reservations');

  DocumentReference<Map<String, dynamic>> _unit(String id) =>
      _db.collection('units').doc(id);

  // ---- Reading ----

  /// The student's own reservations, newest first (sorted on the client so no
  /// composite index is needed).
  Stream<List<Reservation>> watchMine(String uid) => _reservations
      .where('userId', isEqualTo: uid)
      .snapshots()
      .map((s) => _sorted(s.docs.map(Reservation.fromDoc)));

  /// F5-1: every reserved and active booking, for the staff dashboard.
  Stream<List<Reservation>> watchOpen() => _reservations
      .where('status', whereIn: ['reserved', 'active'])
      .snapshots()
      .map((s) => _sorted(s.docs.map(Reservation.fromDoc)));

  /// One reservation, live (status, payments).
  Stream<Reservation?> watchOne(String id) => _reservations
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? Reservation.fromDoc(d) : null);

  Future<Reservation?> get(String id) async {
    final doc = await _reservations.doc(id).get();
    return doc.exists ? Reservation.fromDoc(doc) : null;
  }

  static List<Reservation> _sorted(Iterable<Reservation> list) =>
      list.toList()..sort((a, b) => b.startDate.compareTo(a.startDate));

  // ---- F4: booking ----

  /// Books the first free unit of [model] for [start] and [days]:
  /// reads the candidate units, ignores expired bookings, writes the
  /// reservation and appends the range to the unit's `bookings` in one
  /// transaction.
  Future<Reservation> reserve({
    required EquipmentModel model,
    required List<EquipmentUnit> candidates,
    required AppUser user,
    required DateTime start,
    required int days,
    required PaymentMethod method,
    required int installments,
  }) async {
    final now = JerusalemTime.now();
    final dateBlock =
        ReservationRules.validateDates(now: now, start: start, days: days);
    if (dateBlock != null) {
      throw ReservationException(switch (dateBlock) {
        ReserveBlock.startInPast => ReservationError.startInPast,
        ReserveBlock.startTooFar => ReservationError.startTooFar,
        _ => ReservationError.noDays,
      });
    }
    final priceBlock = PricingRules.validate(
      dailyPrice: model.dailyPrice,
      deviceValue: model.deviceValue,
      days: days,
      method: method,
      installments: installments,
    );
    if (priceBlock != null) {
      throw ReservationException(switch (priceBlock) {
        PricingBlock.noPrice => ReservationError.noPrice,
        PricingBlock.badInstallments => ReservationError.badInstallments,
        PricingBlock.noDays => ReservationError.noDays,
      });
    }

    // F4-6 and F6-8: at most 3 open bookings, none overdue.
    final mine = await _reservations.where('userId', isEqualTo: user.uid).get();
    final open = mine.docs.map(Reservation.fromDoc).where((r) =>
        r.status.isOpen && !r.isExpiredAt(now));
    final studentBlock = ReservationRules.studentBlock(
      openCount: open.length,
      hasOverdue: open.any((r) => r.isOverdueAt(now)),
    );
    if (studentBlock != null) {
      throw ReservationException(studentBlock == ReserveBlock.hasOverdue
          ? ReservationError.hasOverdue
          : ReservationError.maxOpen);
    }

    final quote = PricingRules.quote(
      dailyPrice: model.dailyPrice!,
      deviceValue: model.deviceValue!,
      days: days,
      method: method,
      installments: installments,
    );
    final range = DateRange.ofDays(start, days);
    final ref = _reservations.doc();

    // Units that are free right now first, so a booking for today lands on a
    // unit that can really be handed over.
    final ordered = [...candidates]..sort((a, b) {
        int rank(EquipmentUnit u) => u.status == UnitStatus.available ? 0 : 1;
        final r = rank(a).compareTo(rank(b));
        return r != 0 ? r : a.id.compareTo(b.id);
      });

    late final String unitId;
    late final String branchId;
    await _db.runTransaction((tx) async {
      final bookingsByUnit = <String, List<Booking>>{};
      final branches = <String, String>{};
      final raw = <String, List<dynamic>>{};
      for (final u in ordered) {
        final snap = await tx.get(_unit(u.id));
        if (!snap.exists) continue;
        final data = snap.data()!;
        final status = UnitStatusX.fromKey(data['status']);
        if (status == UnitStatus.maintenance || status == UnitStatus.inReview) {
          continue;
        }
        bookingsByUnit[u.id] = parseBookings(data['bookings']);
        raw[u.id] = List<dynamic>.of((data['bookings'] as List?) ?? const []);
        branches[u.id] = data['branchId'] as String? ?? '';
      }
      final chosen = ReservationRules.allocateUnit(
          bookingsByUnit: bookingsByUnit, range: range, now: now);
      if (chosen == null) {
        throw ReservationException(ReservationError.noUnitFree);
      }
      unitId = chosen;
      branchId = branches[chosen] ?? '';
      // Existing entries are kept as they are (the rules let a student only
      // append one entry); expired ones are ignored when reading.
      final existing = raw[chosen]!;
      tx.set(ref, {
        'unitId': unitId,
        'modelId': model.id,
        'modelName': model.name,
        'userId': user.uid,
        'userName': user.fullName,
        'branchId': branchId,
        'startDate': dateKey(range.start),
        'days': days,
        'endDate': dateKey(range.end),
        'status': ReservationStatus.reserved.key,
        'dailyPrice': model.dailyPrice,
        'deviceValue': model.deviceValue,
        'payment': PaymentPlan.fromQuote(quote).toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'missingComponents': <String>[],
        'chargedComponents': <String>[],
        'lateDays': 0,
        'damageCharge': 0,
        'staffNote': '',
      });
      tx.update(_unit(unitId), {
        'bookings': [
          ...existing,
          Booking(reservationId: ref.id, range: range).toMap(),
        ],
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });

    final created = await ref.get();
    return Reservation.fromDoc(created);
  }

  /// F4-5: the student cancels a booking that was not picked up yet.
  Future<void> cancel(Reservation reservation) =>
      _close(reservation.id, ReservationStatus.cancelled, checkCancel: true);

  /// F6-3: marks one booking as expired and frees its days.
  Future<void> expire(Reservation reservation) =>
      _close(reservation.id, ReservationStatus.expired, checkExpired: true);

  Future<void> _close(
    String id,
    ReservationStatus to, {
    bool checkCancel = false,
    bool checkExpired = false,
  }) async {
    final now = JerusalemTime.now();
    await _db.runTransaction((tx) async {
      final snap = await tx.get(_reservations.doc(id));
      if (!snap.exists) {
        throw ReservationException(ReservationError.reservationNotFound);
      }
      final res = Reservation.fromDoc(snap);
      if (!res.isReserved) {
        if (checkExpired) return; // somebody else already handled it
        throw ReservationException(ReservationError.notReserved);
      }
      if (checkCancel && res.isExpiredAt(now)) {
        throw ReservationException(ReservationError.cannotCancel);
      }
      if (checkExpired && !res.isExpiredAt(now)) return;
      final unitSnap = await tx.get(_unit(res.unitId));
      tx.update(_reservations.doc(id), {
        'status': to.key,
        'statusChangedAt': FieldValue.serverTimestamp(),
      });
      if (unitSnap.exists) {
        tx.update(_unit(res.unitId), {
          'bookings': _without(unitSnap.data(), id),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  /// F6-3: any client that reads expired bookings marks them.
  Future<void> expireStale(Iterable<Reservation> list) async {
    final now = JerusalemTime.now();
    for (final r in list.where((r) => r.isExpiredAt(now))) {
      if (!_expiring.add(r.id)) continue;
      try {
        await expire(r);
      } catch (_) {
        // Not allowed or offline: the next reader tries again.
      } finally {
        _expiring.remove(r.id);
      }
    }
  }

  /// The unit's stored bookings without one reservation. The other entries
  /// are passed through untouched, as the rules require.
  static List<dynamic> _without(
          Map<String, dynamic>? unit, String reservationId) =>
      ((unit?['bookings'] as List?) ?? const [])
          .where((e) => (e as Map)['reservationId'] != reservationId)
          .toList();

  // ---- F7 / F5: payments recorded by the staff ----

  /// Records money received at the office: the listed installment numbers
  /// and/or the deposit. Only the staff may do this (firestore.rules).
  Future<void> recordPayment({
    required String reservationId,
    required String staffUid,
    List<int> installments = const [],
    bool deposit = false,
  }) async {
    await _db.runTransaction((tx) async {
      final ref = _reservations.doc(reservationId);
      final snap = await tx.get(ref);
      if (!snap.exists) {
        throw ReservationException(ReservationError.reservationNotFound);
      }
      final plan = Reservation.fromDoc(snap).payment;
      final now = DateTime.now();
      final records = [...plan.payments];
      final schedule = [
        for (final i in plan.schedule)
          if (installments.contains(i.number) && !i.paid)
            () {
              records.add(PaymentRecord(
                  kind: 'installment', amount: i.amount, at: now, by: staffUid));
              return Installment(
                  number: i.number, amount: i.amount, paid: true, paidAt: now);
            }()
          else
            i,
      ];
      var depositPaid = plan.depositPaid;
      if (deposit && !depositPaid && plan.depositAmount > 0) {
        depositPaid = true;
        records.add(PaymentRecord(
            kind: 'deposit', amount: plan.depositAmount, at: now, by: staffUid));
      }
      tx.update(ref, {
        'payment': PaymentPlan(
          method: plan.method,
          totalAmount: plan.totalAmount,
          depositAmount: plan.depositAmount,
          schedule: schedule,
          depositPaid: depositPaid,
          depositRefund: plan.depositRefund,
          payments: records,
        ).toMap(),
      });
    });
  }

  // ---- F5: handover ----

  /// The staff hands the device over: the scanned unit must be the reserved
  /// one, or another free unit of the same model. Payment must be recorded.
  Future<void> handOver({
    required String reservationId,
    required String scannedUnitId,
    required String staffUid,
  }) async {
    final now = JerusalemTime.now();
    await _db.runTransaction((tx) async {
      final resRef = _reservations.doc(reservationId);
      final resSnap = await tx.get(resRef);
      if (!resSnap.exists) {
        throw ReservationException(ReservationError.reservationNotFound);
      }
      final res = Reservation.fromDoc(resSnap);
      if (!res.isReserved) {
        throw ReservationException(ReservationError.notReserved);
      }
      if (res.isExpiredAt(now)) {
        throw ReservationException(ReservationError.expired);
      }
      if (!res.payment.readyForHandover) {
        throw ReservationException(ReservationError.paymentNotRecorded);
      }
      final scanned = await tx.get(_unit(scannedUnitId));
      if (!scanned.exists) {
        throw ReservationException(ReservationError.unitNotFound);
      }
      final reservedUnit =
          scannedUnitId == res.unitId ? scanned : await tx.get(_unit(res.unitId));
      final data = scanned.data()!;
      final status = UnitStatusX.fromKey(data['status']);
      final usable = status == UnitStatus.available || status == UnitStatus.reserved;
      final scannedBookings = parseBookings(data['bookings']);
      final check = ReservationRules.checkHandover(
        reservedUnitId: res.unitId,
        reservedModelId: res.modelId,
        scannedUnitId: scannedUnitId,
        scannedModelId: data['modelId'] as String? ?? '',
        scannedUnitUsable: usable,
        scannedUnitFreeForRange: ReservationRules.isUnitFree(
          bookings: scannedBookings,
          range: res.range,
          now: now,
          ignoreReservationId: res.id,
        ),
      );
      switch (check) {
        case HandoverCheck.wrongModel:
          throw ReservationException(ReservationError.wrongModel);
        case HandoverCheck.unitBusy:
          throw ReservationException(ReservationError.unitBusy);
        case HandoverCheck.unitUnavailable:
          throw ReservationException(ReservationError.unitUnavailable);
        case HandoverCheck.ok:
        case HandoverCheck.substitute:
          break;
      }

      final mine = Booking(reservationId: res.id, range: res.range, pickedUp: true);
      tx.update(_unit(scannedUnitId), {
        'status': UnitStatus.loaned.key,
        'currentReservationId': res.id,
        'bookings': [
          ...scannedBookings
              .where((b) =>
                  b.reservationId != res.id &&
                  ReservationRules.isBookingLive(b, now))
              .map((b) => b.toMap()),
          mine.toMap(),
        ],
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (check == HandoverCheck.substitute && reservedUnit.exists) {
        tx.update(_unit(res.unitId), {
          'bookings': _without(reservedUnit.data(), res.id),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      tx.update(resRef, {
        'status': ReservationStatus.active.key,
        'unitId': scannedUnitId,
        'handedOverBy': staffUid,
        'handedOverAt': Timestamp.now(),
      });
    });
  }

  // ---- F5 / F7: return ----

  /// The staff receives the device: checks the components, records late days
  /// and damage, settles the deposit and frees (or sends to review) the unit.
  Future<ReturnResult> receiveReturn({
    required String reservationId,
    required String staffUid,
    required List<ItemComponent> expected,
    required Set<String> confirmed,
    required Set<String> reportedPreExisting,
    int damageCharge = 0,
    String staffNote = '',
  }) async {
    final outcome = LoanRules.evaluateReturn(
      expected: expected,
      confirmed: confirmed,
      reportedPreExisting: reportedPreExisting,
    );
    final today = JerusalemTime.now();
    late DepositSettlement settlement;
    await _db.runTransaction((tx) async {
      final resRef = _reservations.doc(reservationId);
      final resSnap = await tx.get(resRef);
      if (!resSnap.exists) {
        throw ReservationException(ReservationError.reservationNotFound);
      }
      final res = Reservation.fromDoc(resSnap);
      if (!res.isActive) throw ReservationException(ReservationError.notActive);
      final unitSnap = await tx.get(_unit(res.unitId));

      final late = ReservationRules.lateDays(res.endDate, today);
      settlement = PricingRules.settle(
        deposit: res.payment.depositAmount,
        dailyPrice: res.dailyPrice,
        lateDays: late,
        damageCharge: damageCharge,
      );
      final plan = res.payment;
      final updatedPlan = PaymentPlan(
        method: plan.method,
        totalAmount: plan.totalAmount,
        depositAmount: plan.depositAmount,
        schedule: plan.schedule,
        depositPaid: plan.depositPaid,
        depositRefund: settlement.refund,
        payments: [
          ...plan.payments,
          PaymentRecord(
              kind: 'refund',
              amount: settlement.refund,
              at: DateTime.now(),
              by: staffUid),
        ],
      );
      tx.update(resRef, {
        'status': ReservationStatus.returned.key,
        'returnedBy': staffUid,
        'returnedAt': Timestamp.now(),
        'missingComponents': outcome.missing,
        'chargedComponents': outcome.charged,
        'lateDays': late,
        'damageCharge': damageCharge,
        'staffNote': staffNote.trim(),
        'payment': updatedPlan.toMap(),
      });
      if (unitSnap.exists) {
        tx.update(_unit(res.unitId), {
          'status': (outcome.complete ? UnitStatus.available : UnitStatus.inReview).key,
          'currentReservationId': null,
          'bookings': _without(unitSnap.data(), res.id),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });
    return ReturnResult(outcome: outcome, settlement: settlement);
  }
}
