import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/domain/staff_code.dart';
import 'package:labai_tracker/l10n/l10n.dart';
import 'package:labai_tracker/models/app_user.dart';
import 'package:labai_tracker/screens/profile_setup_screen.dart';

void main() {
  group('staff login codes', () {
    test('a valid code is exactly six digits', () {
      expect(StaffCode.isValid('123456'), isTrue);
      expect(StaffCode.isValid('012345'), isTrue);
      expect(StaffCode.isValid('12345'), isFalse);
      expect(StaffCode.isValid('1234567'), isFalse);
      expect(StaffCode.isValid('12a456'), isFalse);
      expect(StaffCode.isValid(''), isFalse);
    });

    test('Arabic-Indic digits and spaces are normalised', () {
      expect(StaffCode.normalize(' ١٢٣٤٥٦ '), '123456');
      expect(StaffCode.normalize('۱۲۳۴۵۶'), '123456');
    });

    test('generated codes are six digits, with leading zeros kept', () {
      final random = Random(7);
      for (var i = 0; i < 500; i++) {
        final code = StaffCode.generate(random, (_) => false);
        expect(StaffCode.isValid(code), isTrue, reason: code);
      }
      expect(
          StaffCode.generate(_Fixed(42), (_) => false), '000042');
    });

    test('a used code is never returned', () {
      final used = <String>{};
      final random = Random(1);
      for (var i = 0; i < 300; i++) {
        final code = StaffCode.generate(random, used.contains);
        expect(used.add(code), isTrue);
      }
    });

    test('generation gives up when every code is used', () {
      expect(() => StaffCode.generate(Random(1), (_) => true, maxTries: 5),
          throwsStateError);
    });

    test('the secure generator works and produces different codes', () {
      final r = Random.secure();
      final codes = {for (var i = 0; i < 50; i++) StaffCode.generate(r, (_) => false)};
      expect(codes.length, greaterThan(40));
    });
  });

  group('roles', () {
    AppUser user(String role) =>
        AppUser(uid: 'u', fullName: 'N', studentNo: '', role: role);

    test('student has no staff permissions', () {
      expect(user('student').isStaff, isFalse);
      expect(user('student').isAdmin, isFalse);
    });

    test('staff is staff but not admin', () {
      expect(user('staff').isStaff, isTrue);
      expect(user('staff').isAdmin, isFalse);
    });

    test('admin has the staff permissions plus admin', () {
      expect(user('admin').isStaff, isTrue);
      expect(user('admin').isAdmin, isTrue);
    });
  });

  for (final lang in AppLanguage.all.map((l) => l.code)) {
    testWidgets('who-are-you screen in $lang offers student and staff',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        locale: Locale(lang),
        supportedLocales: AppLanguage.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const ProfileSetupScreen(uid: 'u'),
      ));
      await tester.pump();
      final l = lookupAppLocalizations(Locale(lang));
      expect(find.text(l.whoAreYou), findsOneWidget);
      expect(find.text(l.iAmStudent), findsOneWidget);
      expect(find.text(l.iAmStaff), findsOneWidget);

      await tester.tap(find.text(l.iAmStaff));
      await tester.pump();
      expect(find.text(l.staffCodeLabel), findsOneWidget);
      expect(find.text(l.studentNumber), findsNothing);
    });
  }

  testWidgets('a code with the wrong format is refused before any request',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('en'),
      supportedLocales: AppLanguage.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: ProfileSetupScreen(uid: 'u'),
    ));
    await tester.pump();
    final l = lookupAppLocalizations(const Locale('en'));
    await tester.tap(find.text(l.iAmStaff));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField).first, 'Sam');
    await tester.enterText(find.byType(TextFormField).last, '123');
    await tester.tap(find.text(l.staffLoginAction));
    await tester.pump();
    expect(find.text(l.staffCodeWrong), findsOneWidget);
  });
}

/// A "random" source that always returns the same number.
class _Fixed implements Random {
  _Fixed(this.value);

  final int value;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;

  @override
  int nextInt(int max) => value;
}
