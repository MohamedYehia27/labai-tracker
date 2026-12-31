import '../models/enums.dart';
import 'loan_rules.dart';

/// Dates in the booking rules are calendar days stored as `yyyy-MM-dd`
/// strings and handled as UTC midnight [DateTime]s, so daylight saving never
/// shifts a day. "now" is always the Jerusalem wall-clock time
/// (`JerusalemTime.now()`), passed in so every rule can be unit tested.
DateTime dayOf(DateTime d) => DateTime.utc(d.year, d.month, d.day);

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseDateKey(String key) {
  final p = key.split('-');
  return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

DateTime addDays(DateTime d, int n) => DateTime.utc(d.year, d.month, d.day + n);

/// Whole days from [a] to [b] (b later than a gives a positive number).
int daysBetween(DateTime a, DateTime b) => dayOf(b).difference(dayOf(a)).inDays;

/// A booked period: first day and last day, both included.
class DateRange {
  DateRange(DateTime start, DateTime end)
      : start = dayOf(start),
        end = dayOf(end);

  factory DateRange.ofDays(DateTime start, int days) =>
      DateRange(start, addDays(start, days - 1));

  factory DateRange.fromKeys(String start, String end) =>
      DateRange(parseDateKey(start), parseDateKey(end));

  final DateTime start;
  final DateTime end;

  int get days => daysBetween(start, end) + 1;

  bool overlaps(DateRange other) =>
      !start.isAfter(other.end) && !other.start.isAfter(end);

  bool containsDay(DateTime d) =>
      !dayOf(d).isBefore(start) && !dayOf(d).isAfter(end);
}

/// One entry of a unit's `bookings` array.
class Booking {
  const Booking({
    required this.reservationId,
    required this.range,
    this.pickedUp = false,
  });

  final String reservationId;
  final DateRange range;

  /// True once the staff handed the device over; such a booking blocks its
  /// days until the device is returned, even after the pickup deadline.
  final bool pickedUp;

  Booking copyWith({bool? pickedUp}) => Booking(
      reservationId: reservationId,
      range: range,
      pickedUp: pickedUp ?? this.pickedUp);

  Map<String, dynamic> toMap() => {
        'reservationId': reservationId,
        'start': dateKey(range.start),
        'end': dateKey(range.end),
        'pickedUp': pickedUp,
      };

  factory Booking.fromMap(Map<String, dynamic> m) => Booking(
        reservationId: m['reservationId'] as String? ?? '',
        range: DateRange.fromKeys(m['start'] as String? ?? '1970-01-01',
            m['end'] as String? ?? '1970-01-01'),
        pickedUp: m['pickedUp'] as bool? ?? false,
      );
}

/// Why a booking request is refused. The UI shows a translated message.
enum ReserveBlock {
  startInPast,
  startTooFar,
  noDays,
  maxOpen,
  hasOverdue,
}

enum HandoverCheck {
  /// The scanned unit is the one reserved.
  ok,

  /// Another free unit of the same model: allowed, the reservation moves.
  substitute,
  wrongModel,
  unitBusy,
  unitUnavailable,
}

/// F4, F5, F6 rules. Pure Dart, no Firebase.
class ReservationRules {
  ReservationRules._();

  /// F4-6: open reservations plus active loans per student.
  static const int maxOpen = 3;

  /// F4-2: the start day is today or up to 14 days ahead.
  static const int maxDaysAhead = 14;

  /// F6-1: a reservation that was not picked up by this hour (Jerusalem time)
  /// on its start day is expired.
  static const int pickupDeadlineHour = 21;

  /// Prefix of the student's personal reservation QR (F4-7).
  static const String qrPrefix = 'LABAI-R:';

  static String qrFor(String reservationId) => '$qrPrefix$reservationId';

  /// The reservation id inside a scanned code, or null for any other code.
  static String? parseReservationQr(String raw) {
    final text = raw.trim();
    if (!text.toUpperCase().startsWith(qrPrefix)) return null;
    final id = text.substring(qrPrefix.length).trim();
    return id.isEmpty ? null : id;
  }

  /// Prefix of the QR of a basket booking (F10): one code for all devices.
  static const String groupQrPrefix = 'LABAI-G:';

  static String groupQrFor(String groupId) => '$groupQrPrefix$groupId';

  /// The group id inside a scanned code, or null for any other code.
  static String? parseGroupQr(String raw) {
    final text = raw.trim();
    if (!text.toUpperCase().startsWith(groupQrPrefix)) return null;
    final id = text.substring(groupQrPrefix.length).trim();
    return id.isEmpty ? null : id;
  }

  /// First start day allowed and last start day allowed.
  static DateTime earliestStart(DateTime now) => dayOf(now);
  static DateTime latestStart(DateTime now) =>
      addDays(dayOf(now), maxDaysAhead);

  static DateTime endDateFor(DateTime start, int days) =>
      addDays(start, days - 1);

  /// Days of a booking that ends on [end] and starts on [start].
  static int daysFor(DateTime start, DateTime end) =>
      daysBetween(start, end) + 1;

  /// F4-2, F4-3: checks the dates the student chose. No maximum duration.
  static ReserveBlock? validateDates({
    required DateTime now,
    required DateTime start,
    required int days,
  }) {
    if (days < 1) return ReserveBlock.noDays;
    if (dayOf(start).isBefore(earliestStart(now))) {
      return ReserveBlock.startInPast;
    }
    if (dayOf(start).isAfter(latestStart(now))) return ReserveBlock.startTooFar;
    return null;
  }

  /// F4-6 and F6-8: too many open reservations, or an overdue loan.
  static ReserveBlock? studentBlock({
    required int openCount,
    required bool hasOverdue,
  }) {
    if (hasOverdue) return ReserveBlock.hasOverdue;
    if (openCount >= maxOpen) return ReserveBlock.maxOpen;
    return null;
  }

  // ---- F6: expiry and overdue ----

  /// F6-1: a still-`reserved` booking is expired once the pickup deadline of
  /// its start day has passed.
  static bool isExpired({
    required ReservationStatus status,
    required DateTime startDate,
    required DateTime now,
  }) {
    if (status != ReservationStatus.reserved) return false;
    final deadline = DateTime.utc(
        startDate.year, startDate.month, startDate.day, pickupDeadlineHour);
    return !now.isBefore(deadline);
  }

  /// A booking entry on a unit that still blocks days. Entries of reserved
  /// reservations that were never picked up stop blocking at the deadline
  /// (F6-2), without waiting for anybody to clean them up.
  static bool isBookingLive(Booking booking, DateTime now) {
    if (booking.pickedUp) return true;
    return !isExpired(
        status: ReservationStatus.reserved,
        startDate: booking.range.start,
        now: now);
  }

  /// F6-8: an active loan whose last day has passed.
  static bool isOverdue({
    required ReservationStatus status,
    required DateTime endDate,
    required DateTime now,
  }) =>
      status == ReservationStatus.active && dayOf(now).isAfter(dayOf(endDate));

  /// Whole days a loan is late when it is returned on [returnDay] (0 if on time).
  static int lateDays(DateTime endDate, DateTime returnDay) {
    final late = daysBetween(endDate, returnDay);
    return late > 0 ? late : 0;
  }

  /// F4-5: the student may cancel a reserved booking until its pickup is
  /// over (the deadline of the start day).
  static bool canCancel({
    required ReservationStatus status,
    required DateTime startDate,
    required DateTime now,
  }) =>
      status == ReservationStatus.reserved &&
      !isExpired(status: status, startDate: startDate, now: now);

  // ---- Availability per unit ----

  /// F4-4, F4-5: true when none of the unit's live bookings overlaps [range].
  /// [ignoreReservationId] skips the reservation that is being moved.
  static bool isUnitFree({
    required List<Booking> bookings,
    required DateRange range,
    required DateTime now,
    String? ignoreReservationId,
  }) {
    for (final b in bookings) {
      if (b.reservationId == ignoreReservationId) continue;
      if (!isBookingLive(b, now)) continue;
      if (b.range.overlaps(range)) return false;
    }
    return true;
  }

  /// First free unit for [range], or null. [candidates] are tried in order.
  static String? allocateUnit({
    required Map<String, List<Booking>> bookingsByUnit,
    required DateRange range,
    required DateTime now,
  }) {
    for (final entry in bookingsByUnit.entries) {
      if (isUnitFree(bookings: entry.value, range: range, now: now)) {
        return entry.key;
      }
    }
    return null;
  }

  /// F5-4, F5-5: compares the scanned unit with the reserved one.
  static HandoverCheck checkHandover({
    required String reservedUnitId,
    required String reservedModelId,
    required String scannedUnitId,
    required String scannedModelId,
    required bool scannedUnitUsable,
    required bool scannedUnitFreeForRange,
  }) {
    if (scannedModelId != reservedModelId) return HandoverCheck.wrongModel;
    if (!scannedUnitUsable) return HandoverCheck.unitUnavailable;
    if (scannedUnitId == reservedUnitId) return HandoverCheck.ok;
    return scannedUnitFreeForRange
        ? HandoverCheck.substitute
        : HandoverCheck.unitBusy;
  }

  /// FR-13 kept from F3: damage reports are accepted for 24 hours.
  static bool canReportDamage(DateTime handedOverAt, DateTime now) =>
      LoanRules.canReportDamage(handedOverAt, now);
}
