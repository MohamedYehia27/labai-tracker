import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/app/services.dart';
import 'package:labai_tracker/data/auth_service.dart';
import 'package:labai_tracker/data/staff_roster_repository.dart';
import 'package:labai_tracker/domain/shift_rules.dart';
import 'package:labai_tracker/l10n/l10n.dart';
import 'package:labai_tracker/models/app_user.dart';
import 'package:labai_tracker/models/shift.dart';
import 'package:labai_tracker/models/staff_member.dart';
import 'package:labai_tracker/screens/admin_screen.dart';

class _Roster extends Fake implements StaffRosterRepository {
  _Roster(this.members);

  final List<StaffMember> members;
  List<StaffMember>? removed;
  AppUser? removedBy;

  @override
  Stream<List<StaffMember>> watchAll() => Stream.value(members);

  @override
  Future<void> remove(
      {required Iterable<StaffMember> entries, required AppUser admin}) async {
    removed = entries.toList();
    removedBy = admin;
  }
}

class _Auth extends Fake implements AuthService {
  @override
  Future<String?> ownStaffCode(String uid) async => '222222';
}

StaffMember _m(String code, String name,
        {String role = 'staff',
        bool active = true,
        bool removed = false,
        String? memberId}) =>
    StaffMember(
        code: code,
        fullName: name,
        role: role,
        active: active,
        removed: removed,
        memberId: memberId);

Future<_Roster> _open(WidgetTester t, List<StaffMember> members,
    {Locale locale = const Locale('en')}) async {
  final roster = _Roster(members);
  Services.roster = roster;
  Services.auth = _Auth();
  t.view.physicalSize = const Size(900, 1400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLanguage.supportedLocales,
    home: const Scaffold(
        body: AdminScreen(
            user: AppUser(
                uid: 'admin1',
                fullName: 'Ann',
                studentNo: '',
                role: 'admin'))),
  ));
  await t.pumpAndSettle();
  return roster;
}

void main() {
  final members = [
    _m('222222', 'Ann', role: 'admin'),
    _m('111111', 'Sam'),
    _m('333333', 'Dan', active: false),
    _m('444444', 'Gone', active: false, removed: true),
  ];

  testWidgets('removed people are hidden; the admin has no remove button',
      (t) async {
    await _open(t, members);
    expect(find.text('Sam'), findsOneWidget);
    expect(find.text('Dan'), findsOneWidget); // disabled: still listed
    expect(find.text('Gone'), findsNothing);
    // Sam and Dan can be removed, Ann (you) cannot
    expect(find.byKey(const ValueKey('remove-staff')), findsNWidgets(2));
    expect(find.text('Disable'), findsNothing);
    expect(find.text('Enable'), findsNothing);
  });

  testWidgets('removing asks first, then removes every code of the person',
      (t) async {
    final roster = await _open(t, [
      ...members,
      _m('555555', 'Sam', active: false, memberId: '111111'), // an old code
    ]);
    await t.tap(find.byKey(const ValueKey('remove-staff')).first);
    await t.pumpAndSettle();
    expect(
        find.text('Do you want to remove Sam? They will not be able to sign in any more.'),
        findsOneWidget);
    // cancel: nothing happens
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(roster.removed, isNull);

    await t.tap(find.byKey(const ValueKey('remove-staff')).first);
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Remove staff'));
    await t.pumpAndSettle();
    expect(roster.removed!.map((m) => m.code).toSet(), {'111111', '555555'});
    expect(roster.removedBy?.uid, 'admin1');
    expect(find.text('Sam was removed.'), findsOneWidget);
  });

  testWidgets('the confirmation exists in Arabic and Hebrew', (t) async {
    await _open(t, members, locale: const Locale('ar'));
    await t.tap(find.byKey(const ValueKey('remove-staff')).first);
    await t.pumpAndSettle();
    expect(find.text('هل تريد إزالة Sam؟ لن يستطيع الدخول بعد الآن'),
        findsOneWidget);
    await t.tap(find.text('إلغاء'));
    await t.pumpAndSettle();
    await _open(t, members, locale: const Locale('he'));
    await t.tap(find.byKey(const ValueKey('remove-staff')).first);
    await t.pumpAndSettle();
    expect(find.textContaining('להסיר את Sam'), findsOneWidget);
  });

  test('the shifts of a removed person stay in the payroll of their month', () {
    final roster = [
      _m('444444', 'Gone', active: false, removed: true),
      _m('111111', 'Sam'),
    ];
    Shift s(String code, String name) => Shift(
        id: code,
        uid: 'u$code',
        fullName: name,
        code: code,
        startAt: DateTime.utc(2026, 12, 1, 6),
        endAt: DateTime.utc(2026, 12, 1, 10));
    final summary = ShiftRules.summarize(
        [s('444444', 'Gone'), s('111111', 'Sam')], roster,
        role: 'staff');
    expect(summary.rows.map((r) => r.name), ['Gone', 'Sam']);
    expect(summary.totalMinutes, 480);
  });
}
