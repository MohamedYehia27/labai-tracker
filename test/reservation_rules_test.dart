import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/domain/reservation_rules.dart';
import 'package:labai_tracker/models/enums.dart';

DateTime d(int y, int m, int day, [int h = 0, int min = 0]) =>
    DateTime.utc(y, m, day, h, min);

void main() {
  final today = d(2026, 12, 14, 10);

  group('dates', () {
    test('endDate is the last booked day, both days included', () {
      expect(ReservationRules.endDateFor(d(2026, 12, 20), 7), d(2026, 12, 26));
      expect(ReservationRules.endDateFor(d(2026, 12, 20), 1), d(2026, 12, 20));
      expect(ReservationRules.daysFor(d(2026, 12, 20), d(2026, 12, 26)), 7);
    });

    test('works across month and year ends', () {
      expect(ReservationRules.endDateFor(d(2026, 12, 30), 5), d(2027, 1, 3));
      expect(dateKey(d(2027, 1, 3)), '2027-01-03');
      expect(parseDateKey('2027-01-03'), d(2027, 1, 3));
    });

    test('a start today or up to 14 days ahead is allowed (F4-2)', () {
      expect(
          ReservationRules.validateDates(
              now: today, start: d(2026, 12, 14), days: 3),
          isNull);
      expect(
          ReservationRules.validateDates(
              now: today, start: d(2026, 12, 28), days: 3),
          isNull);
    });

    test('yesterday and day 15 are refused', () {
      expect(
          ReservationRules.validateDates(
              now: today, start: d(2026, 12, 13), days: 3),
          ReserveBlock.startInPast);
      expect(
          ReservationRules.validateDates(
              now: today, start: d(2026, 12, 29), days: 3),
          ReserveBlock.startTooFar);
    });

    test('there is no maximum duration (F4-3)', () {
      expect(
          ReservationRules.validateDates(
              now: today, start: d(2026, 12, 14), days: 400),
          isNull);
      expect(
          ReservationRules.validateDates(
              now: today, start: d(2026, 12, 14), days: 0),
          ReserveBlock.noDays);
    });
  });

  group('overlap (F4-4)', () {
    final range = DateRange.ofDays(d(2026, 12, 20), 7); // 20..26

    test('touching or sharing a day overlaps', () {
      expect(range.overlaps(DateRange.ofDays(d(2026, 12, 26), 3)), isTrue);
      expect(range.overlaps(DateRange.ofDays(d(2026, 12, 18), 3)), isTrue);
      expect(range.overlaps(DateRange.ofDays(d(2026, 12, 22), 1)), isTrue);
    });

    test('the day after the end and the day before the start are free', () {
      expect(range.overlaps(DateRange.ofDays(d(2026, 12, 27), 3)), isFalse);
      expect(range.overlaps(DateRange.ofDays(d(2026, 12, 17), 3)), isFalse);
    });
  });

  group('expiry at 21:00 on the start day (F6-1)', () {
    final start = d(2026, 12, 20);

    bool expired(DateTime now) => ReservationRules.isExpired(
        status: ReservationStatus.reserved, startDate: start, now: now);

    test('not expired before 21:00 on the start day', () {
      expect(expired(d(2026, 12, 20, 20, 59)), isFalse);
      expect(expired(d(2026, 12, 19, 23, 59)), isFalse);
    });

    test('expired from 21:00 on the start day and after', () {
      expect(expired(d(2026, 12, 20, 21)), isTrue);
      expect(expired(d(2026, 12, 22, 8)), isTrue);
    });

    test('only reserved bookings expire', () {
      for (final s in ReservationStatus.values.where(
          (s) => s != ReservationStatus.reserved)) {
        expect(
            ReservationRules.isExpired(
                status: s, startDate: start, now: d(2026, 12, 30)),
            isFalse);
      }
    });
  });

  group('availability ignores expired bookings (F6-2)', () {
    final booking = Booking(
        reservationId: 'r1', range: DateRange.ofDays(d(2026, 12, 20), 3));
    final wanted = DateRange.ofDays(d(2026, 12, 21), 2);

    test('a live booking blocks the days', () {
      expect(
          ReservationRules.isUnitFree(
              bookings: [booking],
              pickedUpIds: {},
              range: wanted,
              now: d(2026, 12, 20, 20)),
          isFalse);
    });

    test('after 21:00 an unpicked booking frees its days', () {
      expect(
          ReservationRules.isUnitFree(
              bookings: [booking],
              pickedUpIds: {},
              range: wanted,
              now: d(2026, 12, 20, 21, 1)),
          isTrue);
    });

    test('a picked-up booking keeps blocking', () {
      expect(
          ReservationRules.isUnitFree(
              bookings: [booking],
              pickedUpIds: {'r1'},
              range: wanted,
              now: d(2026, 12, 21, 12)),
          isFalse);
    });

    test('the reservation being moved does not block itself', () {
      expect(
          ReservationRules.isUnitFree(
              bookings: [booking],
              pickedUpIds: {},
              range: wanted,
              now: d(2026, 12, 20, 10),
              ignoreReservationId: 'r1'),
          isTrue);
    });

    test('allocateUnit returns the first free unit', () {
      final busy = [booking];
      final id = ReservationRules.allocateUnit(
        bookingsByUnit: {'U-01': busy, 'U-02': const [], 'U-03': const []},
        pickedUpIds: {},
        range: wanted,
        now: d(2026, 12, 20, 10),
      );
      expect(id, 'U-02');
      expect(
          ReservationRules.allocateUnit(
              bookingsByUnit: {'U-01': busy},
              pickedUpIds: {},
              range: wanted,
              now: d(2026, 12, 20, 10)),
          isNull);
    });
  });

  group('student limits (F4-6, F6-8)', () {
    test('three open bookings block a fourth', () {
      expect(ReservationRules.studentBlock(openCount: 2, hasOverdue: false),
          isNull);
      expect(ReservationRules.studentBlock(openCount: 3, hasOverdue: false),
          ReserveBlock.maxOpen);
    });

    test('an overdue loan blocks new bookings', () {
      expect(ReservationRules.studentBlock(openCount: 0, hasOverdue: true),
          ReserveBlock.hasOverdue);
    });

    test('overdue starts the day after the end date', () {
      bool overdue(DateTime now) => ReservationRules.isOverdue(
          status: ReservationStatus.active,
          endDate: d(2026, 12, 26),
          now: now);
      expect(overdue(d(2026, 12, 26, 23, 59)), isFalse);
      expect(overdue(d(2026, 12, 27, 0, 1)), isTrue);
    });

    test('late days count whole days after the end date', () {
      expect(ReservationRules.lateDays(d(2026, 12, 26), d(2026, 12, 26)), 0);
      expect(ReservationRules.lateDays(d(2026, 12, 26), d(2026, 12, 25)), 0);
      expect(ReservationRules.lateDays(d(2026, 12, 26), d(2026, 12, 27)), 1);
      expect(ReservationRules.lateDays(d(2026, 12, 26), d(2026, 12, 28)), 2);
    });
  });

  group('cancel (F4-5)', () {
    test('a reserved booking can be cancelled until the pickup deadline', () {
      bool can(ReservationStatus s, DateTime now) => ReservationRules.canCancel(
          status: s, startDate: d(2026, 12, 20), now: now);
      expect(can(ReservationStatus.reserved, d(2026, 12, 20, 12)), isTrue);
      expect(can(ReservationStatus.reserved, d(2026, 12, 20, 21, 5)), isFalse);
      expect(can(ReservationStatus.active, d(2026, 12, 20, 12)), isFalse);
      expect(can(ReservationStatus.cancelled, d(2026, 12, 19)), isFalse);
    });
  });

  group('QR codes (F4-7, F5-3)', () {
    test('the reservation QR has its own prefix', () {
      expect(ReservationRules.qrFor('abc123'), 'LABAI-R:abc123');
      expect(ReservationRules.parseReservationQr('LABAI-R:abc123'), 'abc123');
      expect(ReservationRules.parseReservationQr(' labai-r:abc123 '), 'abc123');
    });

    test('a device sticker is not a reservation QR', () {
      expect(ReservationRules.parseReservationQr('LABAI:L-07'), isNull);
      expect(ReservationRules.parseReservationQr('L-07'), isNull);
      expect(ReservationRules.parseReservationQr('LABAI-R:'), isNull);
    });
  });

  group('handover match (F5-4, F5-5)', () {
    HandoverCheck check({
      String scannedUnit = 'L-07',
      String scannedModel = 'latitude',
      bool usable = true,
      bool free = true,
    }) =>
        ReservationRules.checkHandover(
          reservedUnitId: 'L-07',
          reservedModelId: 'latitude',
          scannedUnitId: scannedUnit,
          scannedModelId: scannedModel,
          scannedUnitUsable: usable,
          scannedUnitFreeForRange: free,
        );

    test('the reserved unit is accepted', () {
      expect(check(), HandoverCheck.ok);
    });

    test('another free unit of the same model is a substitute', () {
      expect(check(scannedUnit: 'latitude-02'), HandoverCheck.substitute);
    });

    test('a unit of another model is refused', () {
      expect(check(scannedUnit: 'W-01', scannedModel: 'rtx'),
          HandoverCheck.wrongModel);
    });

    test('a substitute booked on those days is refused', () {
      expect(check(scannedUnit: 'latitude-02', free: false),
          HandoverCheck.unitBusy);
    });

    test('a unit in maintenance cannot be handed over', () {
      expect(check(usable: false), HandoverCheck.unitUnavailable);
    });
  });
}
