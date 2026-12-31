import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/domain/shift_rules.dart';
import 'package:labai_tracker/models/shift.dart';
import 'package:labai_tracker/models/staff_member.dart';

Shift shift(String id, String code, DateTime start, DateTime? end,
        {String name = 'Sam'}) =>
    Shift(
        id: id,
        uid: 'u-$code',
        fullName: name,
        code: code,
        startAt: start,
        endAt: end);

StaffMember member(String code,
        {String name = 'Sam',
        String role = 'staff',
        bool active = true,
        double? wage,
        String? memberId,
        DateTime? created}) =>
    StaffMember(
        code: code,
        fullName: name,
        role: role,
        active: active,
        hourlyWage: wage,
        memberId: memberId,
        createdAt: created);

void main() {
  group('hours', () {
    test('minutes are whole minutes, seconds dropped, never negative', () {
      final s = DateTime.utc(2026, 12, 1, 8, 0, 0);
      expect(ShiftRules.minutes(s, DateTime.utc(2026, 12, 1, 15, 45, 59)), 465);
      expect(ShiftRules.minutes(s, s), 0);
      expect(ShiftRules.minutes(s, s.subtract(const Duration(hours: 1))), 0);
    });

    test('hours show as h:mm with minute precision', () {
      expect(ShiftRules.formatHm(465), '7:45');
      expect(ShiftRules.formatHm(0), '0:00');
      expect(ShiftRules.formatHm(5), '0:05');
      expect(ShiftRules.formatHm(60 * 100 + 9), '100:09');
    });
  });

  group('salary', () {
    test('salary = hours x hourly wage', () {
      // 8:00 at 40 = 320.00
      expect(ShiftRules.salaryAgorot(480, 40), 32000);
      // 7:45 at 40 = 310.00
      expect(ShiftRules.salaryAgorot(465, 40), 31000);
      // 1:30 at 33.5 = 50.25
      expect(ShiftRules.salaryAgorot(90, 33.5), 5025);
      expect(ShiftRules.salaryAgorot(0, 40), 0);
      expect(ShiftRules.salaryAgorot(600, 0), 0);
    });

    test('money is shown with two decimals and thousands separators', () {
      expect(ShiftRules.formatAgorot(123450), '1,234.50 ₪');
      expect(ShiftRules.formatAgorot(5), '0.05 ₪');
      expect(ShiftRules.formatAgorot(32000), '320.00 ₪');
      expect(ShiftRules.formatAgorot(100000000), '1,000,000.00 ₪');
    });
  });

  group('months (Jerusalem time)', () {
    test('a month starts and ends at Jerusalem midnight', () {
      final dec = ShiftRules.monthRange(2026, 12);
      expect(dec.from, DateTime.utc(2026, 11, 30, 22)); // UTC+2 in winter
      expect(dec.to, DateTime.utc(2026, 12, 31, 22));
      final jul = ShiftRules.monthRange(2026, 7);
      expect(jul.from, DateTime.utc(2026, 6, 30, 21)); // UTC+3 in summer
    });

    test('a shift over midnight counts in the month it started in', () {
      // 31 Dec 22:00 Jerusalem to 1 Jan 02:00
      final start = DateTime.utc(2026, 12, 31, 20);
      expect(ShiftRules.inMonth(start, 2026, 12), isTrue);
      expect(ShiftRules.inMonth(start, 2027, 1), isFalse);
    });

    test('just after Jerusalem midnight belongs to the new month', () {
      final start = DateTime.utc(2026, 12, 31, 22, 30); // 00:30 on 1 Jan
      expect(ShiftRules.inMonth(start, 2026, 12), isFalse);
      expect(ShiftRules.inMonth(start, 2027, 1), isTrue);
    });
  });

  group('monthly summary', () {
    final d1 = DateTime.utc(2026, 12, 1, 6);

    test('hours, wage and salary per employee, with a grand total', () {
      final roster = [
        member('111111', name: 'Sam', wage: 40),
        member('222222', name: 'Ann', wage: 50),
      ];
      final shifts = [
        shift('a', '111111', d1, d1.add(const Duration(hours: 8))),
        shift('b', '111111', d1.add(const Duration(days: 1)),
            d1.add(const Duration(days: 1, hours: 7, minutes: 45))),
        shift('c', '222222', d1, d1.add(const Duration(hours: 4)), name: 'Ann'),
      ];
      final s = ShiftRules.summarize(shifts, roster);
      expect(s.rows.map((r) => r.name), ['Ann', 'Sam']);
      final sam = s.rows.last;
      expect(sam.closedCount, 2);
      expect(sam.minutes, 480 + 465);
      expect(sam.salaryAgorot, 32000 + 31000);
      expect(s.rows.first.salaryAgorot, 20000);
      expect(s.totalMinutes, 480 + 465 + 240);
      expect(s.totalSalaryAgorot, 63000 + 20000);
    });

    test('an open shift is flagged but not counted', () {
      final s = ShiftRules.summarize([
        shift('a', '111111', d1, d1.add(const Duration(hours: 2))),
        shift('b', '111111', d1.add(const Duration(days: 1)), null),
      ], [
        member('111111', wage: 40)
      ]);
      final r = s.rows.single;
      expect(r.closedCount, 1);
      expect(r.openCount, 1);
      expect(r.minutes, 120);
      expect(r.salaryAgorot, 8000);
    });

    test('a new login code keeps one row, with the current wage', () {
      final roster = [
        member('111111',
            active: false,
            wage: 30,
            memberId: '111111',
            created: DateTime.utc(2026, 1, 1)),
        member('999999',
            wage: 45, memberId: '111111', created: DateTime.utc(2026, 11, 1)),
      ];
      final s = ShiftRules.summarize([
        shift('a', '111111', d1, d1.add(const Duration(hours: 2))),
        shift('b', '999999', d1.add(const Duration(days: 2)),
            d1.add(const Duration(days: 2, hours: 2))),
      ], roster);
      expect(s.rows, hasLength(1));
      expect(s.rows.single.minutes, 240);
      expect(s.rows.single.wage, 45);
      expect(s.rows.single.salaryAgorot, 18000);
    });

    test('no wage set gives no salary; an unknown code still shows hours', () {
      final s = ShiftRules.summarize([
        shift('a', '111111', d1, d1.add(const Duration(hours: 3))),
        shift('b', '555555', d1, d1.add(const Duration(hours: 1)),
            name: 'Gone'),
      ], [
        member('111111')
      ]);
      expect(
          s.rows.every((r) => r.wage == null && r.salaryAgorot == 0), isTrue);
      expect(s.totalMinutes, 240);
      expect(s.totalSalaryAgorot, 0);
    });

    test('the payroll lists staff only, not admins', () {
      final roster = [
        member('111111', name: 'Sam', wage: 40),
        member('222222', name: 'Ann', role: 'admin', wage: 90),
      ];
      final shifts = [
        shift('a', '111111', d1, d1.add(const Duration(hours: 2))),
        shift('b', '222222', d1, d1.add(const Duration(hours: 5)), name: 'Ann'),
        shift('c', '999999', d1, d1.add(const Duration(hours: 1)),
            name: 'Gone'),
      ];
      final s = ShiftRules.summarize(shifts, roster, role: 'staff');
      expect(s.rows.map((r) => r.name), ['Sam']);
      expect(s.totalMinutes, 120);
      expect(s.totalSalaryAgorot, 8000);
    });

    test('an empty month has no rows and a zero total', () {
      final s = ShiftRules.summarize([], [member('111111', wage: 40)]);
      expect(s.rows, isEmpty);
      expect(s.totalMinutes, 0);
      expect(s.totalSalaryAgorot, 0);
    });
  });
}
