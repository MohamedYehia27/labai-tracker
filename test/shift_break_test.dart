import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/domain/shift_rules.dart';
import 'package:labai_tracker/l10n/l10n.dart';
import 'package:labai_tracker/models/shift.dart';
import 'package:labai_tracker/screens/staff/my_shift_screen.dart';
import 'package:labai_tracker/screens/staff/receive_return_screen.dart';
import 'package:labai_tracker/screens/staff/shift_card.dart';
import 'package:labai_tracker/widgets/shift_widgets.dart';

final _start = DateTime.utc(2026, 12, 1, 6); // 08:00 Jerusalem
DateTime _at(int h, [int m = 0]) => DateTime.utc(2026, 12, 1, h, m);

Shift _shift({
  DateTime? end,
  List<ShiftBreak> breaks = const [],
  bool onBreak = false,
}) =>
    Shift(
        id: 's',
        uid: 'u',
        fullName: 'Sam',
        code: '111111',
        startAt: _start,
        endAt: end,
        breaks: breaks,
        onBreak: onBreak);

Widget _app(Widget home) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLanguage.supportedLocales,
      home: Scaffold(body: home),
    );

void main() {
  group('break time is not working time', () {
    test('finished breaks are subtracted', () {
      final s = _shift(end: _at(14), breaks: [
        ShiftBreak(start: _at(8), end: _at(8, 30)),
        ShiftBreak(start: _at(11), end: _at(11, 15)),
      ]);
      expect(ShiftRules.worked(s, _at(20)), const Duration(hours: 7, minutes: 15));
      expect(ShiftRules.closedMinutes([s]), 7 * 60 + 15);
    });

    test('a running break counts until now', () {
      final s = _shift(breaks: [ShiftBreak(start: _at(8))], onBreak: true);
      expect(ShiftRules.worked(s, _at(9)), const Duration(hours: 2));
      expect(ShiftRules.worked(s, _at(10)), const Duration(hours: 2));
    });

    test('after an admin correction only the part inside the shift counts', () {
      final breaks = [ShiftBreak(start: _at(8), end: _at(9))];
      expect(ShiftRules.worked(_shift(end: _at(8, 30), breaks: breaks), _at(20)),
          const Duration(hours: 2));
      expect(ShiftRules.worked(_shift(end: _at(7), breaks: breaks), _at(20)),
          const Duration(hours: 1));
    });
  });

  testWidgets('card: start when closed; break and end while working',
      (t) async {
    final calls = <String>[];
    Widget card(Shift? open) => _app(ShiftCard(
          open: open,
          busy: false,
          onStart: () => calls.add('start'),
          onBreak: (_) => calls.add('break'),
          onResume: (_) => calls.add('resume'),
          onEnd: (_) => calls.add('end'),
          now: () => _start.add(const Duration(hours: 2, seconds: 5)),
        ));

    await t.pumpWidget(card(null));
    await t.tap(find.text('Start shift'));

    await t.pumpWidget(card(_shift()));
    expect(find.text('2:00:05'), findsOneWidget);
    await t.tap(find.text('Break'));
    await t.tap(find.text('End shift'));

    await t.pumpWidget(
        card(_shift(breaks: [ShiftBreak(start: _at(7))], onBreak: true)));
    expect(find.text('1:00:00'), findsOneWidget);
    expect(find.textContaining('On a break'), findsOneWidget);
    await t.tap(find.text('Resume'));

    expect(calls, ['start', 'break', 'end', 'resume']);
  });

  testWidgets('month summary and tile show worked hours, never a wage',
      (t) async {
    final s = _shift(
        end: _at(14), breaks: [ShiftBreak(start: _at(8), end: _at(8, 30))]);
    await t.pumpWidget(_app(Column(children: [
      MonthSummary(shifts: [s, _shift()]),
      ShiftTile(shift: s),
    ])));
    expect(find.text('Hours this month: 7:30'), findsOneWidget);
    expect(find.text('Shifts: 1'), findsOneWidget);
    expect(find.text('7:30 h'), findsOneWidget);
    expect(find.text('Break: 0:30'), findsOneWidget);
    expect(find.textContaining('₪'), findsNothing);
  });

  test('damage charge accepts Arabic digits', () {
    expect(parseCharge('150'), 150);
    expect(parseCharge('١٥٠'), 150);
    expect(parseCharge(''), 0);
  });
}
