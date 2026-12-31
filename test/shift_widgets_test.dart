import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/l10n/app_localizations.dart';
import 'package:labai_tracker/models/shift.dart';
import 'package:labai_tracker/screens/admin_screen.dart';
import 'package:labai_tracker/screens/payroll_screen.dart';
import 'package:labai_tracker/widgets/shift_widgets.dart';

Widget app(Widget home, {Locale locale = const Locale('en')}) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: home),
    );

void main() {
  final start = DateTime.utc(2026, 12, 1, 6, 0); // 08:00 Jerusalem
  Shift closed({String? editedBy}) => Shift(
      id: 's',
      uid: 'u',
      fullName: 'Sam',
      code: '111111',
      startAt: start,
      endAt: DateTime.utc(2026, 12, 1, 13, 45), // 15:45 Jerusalem
      editedBy: editedBy,
      editedByName: editedBy == null ? null : 'Ann');

  testWidgets('a shift tile shows times in Jerusalem time and h:mm hours',
      (tester) async {
    await tester.pumpWidget(app(ShiftTile(shift: closed())));
    expect(find.text('08:00 – 15:45'), findsOneWidget);
    expect(find.text('7:45 h'), findsOneWidget);
    expect(find.textContaining('Corrected'), findsNothing);
  });

  testWidgets('a corrected shift says who corrected it', (tester) async {
    await tester.pumpWidget(app(ShiftTile(shift: closed(editedBy: 'a1'))));
    expect(find.text('Corrected by Ann'), findsOneWidget);
  });

  testWidgets('an open shift shows "In progress"', (tester) async {
    final open = Shift(
        id: 's', uid: 'u', fullName: 'Sam', code: '111111', startAt: start);
    await tester.pumpWidget(
        app(ShiftTile(shift: open, now: start.add(const Duration(hours: 1)))));
    expect(find.text('In progress'), findsOneWidget);
  });

  testWidgets('the shift tile has no wage or salary', (tester) async {
    await tester.pumpWidget(app(ShiftTile(shift: closed())));
    expect(find.textContaining('₪'), findsNothing);
  });

  testWidgets('closing a forgotten shift needs an end after the start',
      (tester) async {
    final open = Shift(
        id: 's', uid: 'u', fullName: 'Sam', code: '111111', startAt: start);
    ({DateTime start, DateTime end})? result;
    await tester.pumpWidget(app(Builder(
      builder: (context) => TextButton(
        onPressed: () async => result = await showDialog(
            context: context,
            builder: (_) => EditShiftDialog(
                shift: open, now: start.add(const Duration(hours: 5)))),
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Close shift'), findsWidgets);
    // end defaults to "now" (5 hours after the start): valid
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(result?.end, start.add(const Duration(hours: 5)));
  });

  testWidgets('a correction with the end before the start is refused',
      (tester) async {
    final shift = Shift(
        id: 's',
        uid: 'u',
        fullName: 'Sam',
        code: '111111',
        startAt: start,
        endAt: start); // end == start: not after
    await tester.pumpWidget(app(EditShiftDialog(
        shift: shift, now: start.add(const Duration(hours: 5)))));
    expect(find.textContaining('after the start'), findsOneWidget);
    final save = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(save.onPressed, isNull);
  });

  group('hourly wage input', () {
    test('accepts 0 to 1000 with . or , and Arabic digits', () {
      expect(parseWage('40'), 40);
      expect(parseWage('42,5'), 42.5);
      expect(parseWage(' 0 '), 0);
      expect(parseWage('١٢٠'), 120);
      expect(parseWage('1000'), 1000);
    });

    test('rejects negative, too big and text', () {
      expect(parseWage('-1'), isNull);
      expect(parseWage('1001'), isNull);
      expect(parseWage('abc'), isNull);
      expect(parseWage(''), isNull);
    });
  });

  testWidgets('add staff dialog returns the wage; a bad wage blocks adding',
      (tester) async {
    ({String name, String role, double? wage})? result;
    await tester.pumpWidget(app(Builder(
      builder: (context) => TextButton(
        onPressed: () async => result = await showDialog(
            context: context, builder: (_) => const AddStaffDialog()),
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Dana Levi');
    await tester.enterText(fields.at(1), '5000');
    await tester.pump();
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull);
    expect(find.textContaining('0 to 1000'), findsOneWidget);
    await tester.enterText(fields.at(1), '42.5');
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(result, (name: 'Dana Levi', role: 'staff', wage: 42.5));
  });

  testWidgets('edit wage dialog opens, closes and reopens without errors',
      (tester) async {
    double? result;
    await tester.pumpWidget(app(Builder(
      builder: (context) => TextButton(
        onPressed: () async => result = await showDialog(
            context: context,
            builder: (_) => const EditWageDialog(initial: 40)),
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('40'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '55');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(result, 55);
    expect(tester.takeException(), isNull);
  });
}
