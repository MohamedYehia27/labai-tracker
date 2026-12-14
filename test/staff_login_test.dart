import 'dart:math';

import 'package:flutter/material.dart';
import 'package:labai_tracker/app/locale_controller.dart';
import 'package:labai_tracker/app/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:labai_tracker/app/app_info.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/domain/staff_code.dart';
import 'package:labai_tracker/l10n/l10n.dart';
import 'package:labai_tracker/data/auth_service.dart';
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
      expect(StaffCode.generate(_Fixed(42), (_) => false), '000042');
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
      final codes = {
        for (var i = 0; i < 50; i++) StaffCode.generate(r, (_) => false)
      };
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
      expect(find.text(l.welcomeTo(appName)), findsOneWidget);
      expect(l.welcomeTo(appName), contains('Grab&Go'));
      expect(tester.getTopLeft(find.text(l.welcomeTo(appName))).dy,
          lessThan(tester.getTopLeft(find.text(l.whoAreYou)).dy));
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

  group('admin option', () {
    Future<void> open(
        WidgetTester tester, String lang, StaffLogin login) async {
      await tester.pumpWidget(MaterialApp(
        locale: Locale(lang),
        supportedLocales: AppLanguage.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: ProfileSetupScreen(uid: 'u', staffLogin: login),
      ));
      await tester.pump();
    }

    Future<void> submit(
        WidgetTester tester, String card, String name, String code) async {
      await tester.tap(find.text(card));
      await tester.pump();
      await tester.enterText(find.byType(TextFormField).at(0), name);
      await tester.enterText(find.byType(TextFormField).at(1), code);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      await tester.pump();
    }

    for (final lang in AppLanguage.all.map((l) => l.code)) {
      testWidgets('third card "admin" is shown and opens admin sign-in ($lang)',
          (tester) async {
        await open(tester, lang, _neverCalled);
        final l = lookupAppLocalizations(Locale(lang));
        expect(find.text(l.iAmStudent), findsOneWidget);
        expect(find.text(l.iAmStaff), findsOneWidget);
        expect(find.text(l.iAmAdmin), findsOneWidget);
        expect(find.text(l.iAmAdminHint), findsOneWidget);
        expect(
            find.byIcon(Icons.admin_panel_settings_outlined), findsOneWidget);
        await tester.tap(find.text(l.iAmAdmin));
        await tester.pump();
        expect(find.text(l.adminLoginTitle), findsOneWidget);
        expect(find.text(l.staffCodeLabel), findsOneWidget);
        expect(find.text(l.studentNumber), findsNothing);
      });
    }

    testWidgets('admin card signs in with role admin', (tester) async {
      String? role;
      await open(tester, 'en', _capture((r) => role = r));
      final l = lookupAppLocalizations(const Locale('en'));
      await submit(tester, l.iAmAdmin, 'Dana Levi', '123456');
      expect(role, 'admin');
    });

    testWidgets('staff card signs in with role staff', (tester) async {
      String? role;
      await open(tester, 'en', _capture((r) => role = r));
      final l = lookupAppLocalizations(const Locale('en'));
      await submit(tester, l.iAmStaff, 'Sam Cohen', '123456');
      expect(role, 'staff');
    });

    testWidgets('a staff code on the admin card: "not for an admin"',
        (tester) async {
      await open(tester, 'en', _refuse);
      final l = lookupAppLocalizations(const Locale('en'));
      await submit(tester, l.iAmAdmin, 'Sam Cohen', '123456');
      expect(find.text('This code is not for an admin.'), findsOneWidget);
    });

    testWidgets('an admin code on the staff card: "use the Admin option"',
        (tester) async {
      await open(tester, 'en', _refuse);
      final l = lookupAppLocalizations(const Locale('en'));
      await submit(tester, l.iAmStaff, 'Dana Levi', '123456');
      expect(find.textContaining('use the Admin option'), findsOneWidget);
    });

    testWidgets('the new messages exist in all three languages',
        (tester) async {
      for (final lang in AppLanguage.all.map((l) => l.code)) {
        final l = lookupAppLocalizations(Locale(lang));
        expect(l.adminCodeNotAdmin, isNotEmpty);
        expect(l.staffCodeUseAdmin, isNotEmpty);
        expect(l.iAmAdminHint, isNotEmpty);
      }
      expect(lookupAppLocalizations(const Locale('ar')).adminCodeNotAdmin,
          'هذا الرمز ليس لمدير.');
    });
  });

  group('language button on the who-are-you screen', () {
    Future<void> open(WidgetTester tester, String lang) async {
      SharedPreferences.setMockInitialValues({});
      await Services.locale.load();
      await tester.pumpWidget(MaterialApp(
        locale: Locale(lang),
        supportedLocales: AppLanguage.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const ProfileSetupScreen(uid: 'u'),
      ));
      await tester.pump();
    }

    testWidgets('sits at the right in English and at the left in Arabic/Hebrew',
        (tester) async {
      final width =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      await open(tester, 'en');
      expect(find.byIcon(Icons.language), findsOneWidget);
      expect(tester.getCenter(find.byKey(const ValueKey('language-button'))).dx,
          greaterThan(width / 2));
      for (final lang in ['ar', 'he']) {
        await open(tester, lang);
        expect(
            tester.getCenter(find.byKey(const ValueKey('language-button'))).dx,
            lessThan(width / 2),
            reason: lang);
      }
    });

    testWidgets('lists the three languages and switches the app language',
        (tester) async {
      await open(tester, 'en');
      await tester.tap(find.byKey(const ValueKey('language-button')));
      await tester.pumpAndSettle();
      expect(find.text('العربية'), findsOneWidget);
      expect(find.text('עברית'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      await tester.tap(find.text('עברית'));
      await tester.pumpAndSettle();
      expect(Services.locale.code, 'he');
      expect(Services.locale.hasChosen, isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(LocaleController.prefsKey), 'he');
    });
  });
}

Future<void> _neverCalled(
        {required String uid,
        required String fullName,
        required String code,
        required String role,
        String? language}) async =>
    throw StateError('should not sign in');

Future<void> _refuse(
        {required String uid,
        required String fullName,
        required String code,
        required String role,
        String? language}) async =>
    throw InvalidStaffCodeException();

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

StaffLogin _capture(void Function(String role) onRole) => ({
      required String uid,
      required String fullName,
      required String code,
      required String role,
      String? language,
    }) async =>
        onRole(role);
