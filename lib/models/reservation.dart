import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/reservation_rules.dart';
import 'enums.dart';
import 'localized_text.dart';
import 'payment_plan.dart';

/// A student's booking of one unit of a model for a range of days, from the
/// reservation until the device is back. Firestore collection `reservations`.
class Reservation {
  const Reservation({
    required this.id,
    required this.unitId,
    required this.modelId,
    required this.modelName,
    required this.userId,
    required this.userName,
    required this.startDate,
    required this.days,
    required this.endDate,
    required this.status,
    required this.dailyPrice,
    required this.deviceValue,
    required this.payment,
    this.modelNameI18n = const LText.empty(),
    this.branchId = '',
    this.createdAt,
    this.handedOverBy,
    this.handedOverAt,
    this.returnedBy,
    this.returnedAt,
    this.missingComponents = const [],
    this.chargedComponents = const [],
    this.lateDays = 0,
    this.damageCharge = 0,
    this.staffNote = '',
    this.groupId,
  });

  final String id;

  /// The physical unit (its code is printed on the sticker). Allocated at
  /// booking time; the staff may swap it at handover for another free unit
  /// of the same model.
  final String unitId;
  final String modelId;
  final String modelName;
  final LText modelNameI18n;
  final String userId;
  final String userName;
  final String branchId;

  final DateTime startDate;
  final int days;

  /// Last booked day (return day).
  final DateTime endDate;
  final ReservationStatus status;
  final int dailyPrice;
  final int deviceValue;
  final PaymentPlan payment;

  final DateTime? createdAt;
  final String? handedOverBy;
  final DateTime? handedOverAt;
  final String? returnedBy;
  final DateTime? returnedAt;
  final List<String> missingComponents;
  final List<String> chargedComponents;
  final int lateDays;
  final int damageCharge;
  final String staffNote;

  /// F10: set when the booking was made from the basket; all bookings of one
  /// basket share it (collection `reservationGroups`).
  final String? groupId;

  String get unitCode => unitId;
  String get qr => ReservationRules.qrFor(id);
  bool get isActive => status == ReservationStatus.active;
  bool get isReserved => status == ReservationStatus.reserved;

  String titleFor(String lang) =>
      modelNameI18n.isEmpty ? modelName : modelNameI18n.of(lang);

  DateRange get range => DateRange(startDate, endDate);

  /// F6-1: a reserved booking whose pickup deadline passed.
  bool isExpiredAt(DateTime now) => ReservationRules.isExpired(
      status: status, startDate: startDate, now: now);

  /// F6-8: an active loan past its last day.
  bool isOverdueAt(DateTime now) =>
      ReservationRules.isOverdue(status: status, endDate: endDate, now: now);

  factory Reservation.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    DateTime? ts(Object? v) => v is Timestamp ? v.toDate() : null;
    List<String> strings(Object? v) =>
        (v as List?)?.map((e) => e.toString()).toList() ?? const [];
    final start = parseDateKey(d['startDate'] as String? ?? '1970-01-01');
    final days = (d['days'] as num?)?.toInt() ?? 1;
    return Reservation(
      id: doc.id,
      unitId: d['unitId'] as String? ?? '',
      modelId: d['modelId'] as String? ?? '',
      modelName: d['modelName'] as String? ?? '',
      modelNameI18n: LText.fromRaw(d['modelNameI18n']),
      userId: d['userId'] as String? ?? '',
      userName: d['userName'] as String? ?? '',
      branchId: d['branchId'] as String? ?? '',
      startDate: start,
      days: days,
      endDate: d['endDate'] is String
          ? parseDateKey(d['endDate'] as String)
          : ReservationRules.endDateFor(start, days),
      status: ReservationStatusX.fromKey(d['status']),
      dailyPrice: (d['dailyPrice'] as num?)?.toInt() ?? 0,
      deviceValue: (d['deviceValue'] as num?)?.toInt() ?? 0,
      payment: PaymentPlan.fromMap(
          Map<String, dynamic>.from((d['payment'] as Map?) ?? const {})),
      createdAt: ts(d['createdAt']),
      handedOverBy: d['handedOverBy'] as String?,
      handedOverAt: ts(d['handedOverAt']),
      returnedBy: d['returnedBy'] as String?,
      returnedAt: ts(d['returnedAt']),
      missingComponents: strings(d['missingComponents']),
      chargedComponents: strings(d['chargedComponents']),
      lateDays: (d['lateDays'] as num?)?.toInt() ?? 0,
      damageCharge: (d['damageCharge'] as num?)?.toInt() ?? 0,
      staffNote: d['staffNote'] as String? ?? '',
      groupId: d['groupId'] as String?,
    );
  }
}
