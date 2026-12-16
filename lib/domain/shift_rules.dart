import '../models/shift.dart';
import '../models/staff_member.dart';
import 'jerusalem_time.dart';

/// Hours and pay of one employee for one month.
class PayrollRow {
  const PayrollRow({
    required this.key,
    required this.name,
    required this.shifts,
    required this.closedCount,
    required this.openCount,
    required this.minutes,
    required this.wage,
    required this.salaryAgorot,
  });

  /// Stable id of the person (the member id of the roster entry).
  final String key;
  final String name;
  final List<Shift> shifts;
  final int closedCount;
  final int openCount;

  /// Whole minutes of the closed shifts.
  final int minutes;

  /// Hourly wage in shekels, or null when none was set.
  final double? wage;
  final int salaryAgorot;
}

class PayrollSummary {
  const PayrollSummary(this.rows, this.totalMinutes, this.totalSalaryAgorot);

  final List<PayrollRow> rows;
  final int totalMinutes;
  final int totalSalaryAgorot;
}

/// Pure rules for the staff hours and pay (no Firebase, easy to test).
class ShiftRules {
  ShiftRules._();

  /// Whole minutes between [start] and [end]; never negative. The seconds are
  /// dropped, so hours show with minute precision.
  static int minutes(DateTime start, DateTime end) {
    final m = end.difference(start).inMinutes;
    return m < 0 ? 0 : m;
  }

  /// "7:45" for 465 minutes; hours are not padded, minutes always are.
  static String formatHm(int minutes) {
    final m = minutes < 0 ? 0 : minutes;
    return '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}';
  }

  /// Time of [shift] spent on breaks, counted only inside the shift (an admin
  /// may have moved the start or the end). A running break counts until
  /// [until].
  static Duration breakTime(Shift shift, DateTime until) {
    final end = shift.endAt ?? until;
    var total = Duration.zero;
    for (final b in shift.breaks) {
      final from =
          b.start.isAfter(shift.startAt) ? b.start : shift.startAt;
      final bEnd = b.end ?? end;
      final to = bEnd.isBefore(end) ? bEnd : end;
      if (to.isAfter(from)) total += to.difference(from);
    }
    return total;
  }

  /// Working time of [shift] up to [until] (or its end): breaks excluded.
  static Duration worked(Shift shift, DateTime until) {
    final d = (shift.endAt ?? until).difference(shift.startAt) -
        breakTime(shift, until);
    return d.isNegative ? Duration.zero : d;
  }

  /// "7:05:09", for the live counter.
  static String formatHms(Duration d) =>
      '${formatHm(d.inMinutes)}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  /// Salary in agorot (1/100 shekel): total minutes x hourly wage, rounded
  /// once. Computed in whole agorot so it never drifts.
  static int salaryAgorot(int minutes, double wage) {
    final wageAgorot = (wage * 100).round();
    return (minutes * wageAgorot / 60).round();
  }

  /// "1,234.50 ₪".
  static String formatAgorot(int agorot) {
    final shekels = agorot ~/ 100;
    final rest = (agorot % 100).toString().padLeft(2, '0');
    final digits = shekels.toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
      buf.write(digits[i]);
    }
    return '$buf.$rest ₪';
  }

  /// First instant of the month and of the next one, in Jerusalem time, as
  /// UTC instants: a shift belongs to the month it STARTED in.
  static ({DateTime from, DateTime to}) monthRange(int year, int month) {
    JerusalemTime.ensureInitialized();
    final from = JerusalemTime.at(DateTime.utc(year, month, 1), 0).toUtc();
    final next = month == 12
        ? JerusalemTime.at(DateTime.utc(year + 1, 1, 1), 0).toUtc()
        : JerusalemTime.at(DateTime.utc(year, month + 1, 1), 0).toUtc();
    return (from: from, to: next);
  }

  /// Does a shift that started at [start] belong to this month?
  static bool inMonth(DateTime start, int year, int month) {
    final r = monthRange(year, month);
    final s = start.toUtc();
    return !s.isBefore(r.from) && s.isBefore(r.to);
  }

  /// Working minutes of the closed shifts of a list (breaks excluded).
  static int closedMinutes(Iterable<Shift> shifts) => shifts
      .where((s) => !s.isOpen)
      .fold(0, (sum, s) => sum + worked(s, s.endAt!).inMinutes);

  /// Groups the month's shifts by person and prices them. A person who got a
  /// new login code keeps one row: roster entries share a member id.
  /// With [role] only the shifts of people with that roster role are listed
  /// (the payroll screen uses `staff`: admins do not work shifts).
  static PayrollSummary summarize(List<Shift> shifts, List<StaffMember> roster,
      {String? role}) {
    final byCode = {for (final m in roster) m.code: m};
    if (role != null) {
      shifts = shifts.where((s) => byCode[s.code]?.role == role).toList();
    }
    final groups = <String, List<Shift>>{};
    for (final s in shifts) {
      final key = byCode[s.code]?.memberId ?? s.code;
      groups.putIfAbsent(key, () => []).add(s);
    }
    final rows = <PayrollRow>[];
    groups.forEach((key, list) {
      final entries = roster.where((m) => m.memberId == key).toList()
        ..sort((a, b) {
          if (a.active != b.active) return a.active ? -1 : 1;
          return (b.createdAt ?? DateTime(0))
              .compareTo(a.createdAt ?? DateTime(0));
        });
      final current = entries.isEmpty ? null : entries.first;
      list.sort((a, b) => a.startAt.compareTo(b.startAt));
      final minutesTotal = closedMinutes(list);
      final wage = current?.hourlyWage;
      rows.add(PayrollRow(
        key: key,
        name: current?.fullName ?? list.last.fullName,
        shifts: list,
        closedCount: list.where((s) => !s.isOpen).length,
        openCount: list.where((s) => s.isOpen).length,
        minutes: minutesTotal,
        wage: wage,
        salaryAgorot: wage == null ? 0 : salaryAgorot(minutesTotal, wage),
      ));
    });
    rows.sort((a, b) => a.name.compareTo(b.name));
    return PayrollSummary(
      rows,
      rows.fold(0, (s, r) => s + r.minutes),
      rows.fold(0, (s, r) => s + r.salaryAgorot),
    );
  }
}
