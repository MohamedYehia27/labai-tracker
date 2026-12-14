import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/l10n/app_localizations.dart';
import 'package:labai_tracker/screens/admin_screen.dart';

void main() {
  testWidgets('add-staff dialog opens, closes and reopens without errors',
      (tester) async {
    ({String name, String role, double? wage})? result;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => result = await showDialog(
              context: context,
              builder: (_) => const AddStaffDialog(),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ));

    // Open, type, cancel (closing animation runs while the field is gone).
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(AddStaffDialog), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Dana Levi');
    await tester.pump();
    await tester.tap(find.byType(TextButton).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.byType(AddStaffDialog), findsNothing);
    expect(result, isNull);

    // Open again: starts empty, add button disabled, then submit.
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        isEmpty);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull);
    await tester.enterText(find.byType(TextField).first, 'Sam Cohen');
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(result, (name: 'Sam Cohen', role: 'staff', wage: null));
    expect(tester.takeException(), isNull);
  });
}
