import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/app/services.dart';
import 'package:labai_tracker/data/auth_service.dart';
import 'package:labai_tracker/data/reservation_repository.dart';
import 'package:labai_tracker/l10n/l10n.dart';
import 'package:labai_tracker/models/app_user.dart';
import 'package:labai_tracker/models/reservation.dart';
import 'package:labai_tracker/screens/home_shell.dart';
import 'package:labai_tracker/widgets/bottom_nav_bar.dart';

class _NoBookings extends Fake implements ReservationRepository {
  @override
  Stream<List<Reservation>> watchMine(String uid) => const Stream.empty();

  @override
  Future<void> expireStale(Iterable<Reservation> list) async {}
}

class _Auth extends Fake implements AuthService {
  _Auth(this.access);

  final bool access;
  final probed = <String>[];

  @override
  Future<bool> hasStaffAccess(String uid,
      {int attempts = 3,
      Duration retryDelay = const Duration(seconds: 2)}) async {
    probed.add(uid);
    return access;
  }
}

AppUser _user(String uid, String role) =>
    AppUser(uid: uid, fullName: 'Test', studentNo: '', role: role);

Future<void> _signIn(WidgetTester t, AppUser user,
    {Locale locale = const Locale('en'),
    Future<void> Function()? onAccessLost}) async {
  await t.pumpWidget(MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLanguage.supportedLocales,
    home: HomeShell.forUser(user,
        pageBuilder: (tab) => Text('page ${tab.name}'),
        onAccessLost: onAccessLost),
  ));
  await t.pumpAndSettle();
}

/// The tabs on screen, in display order.
List<NavTab> _shown(WidgetTester t) {
  final found = [
    for (final tab in NavTab.values)
      if (find.byKey(ValueKey('nav-${tab.name}')).evaluate().isNotEmpty) tab,
  ];
  double x(NavTab tab) =>
      t.getCenter(find.byKey(ValueKey('nav-${tab.name}'))).dx;
  return found..sort((a, b) => x(a).compareTo(x(b)));
}

const _student = [NavTab.home, NavTab.catalog, NavTab.myLoans, NavTab.profile];
const _staff = [NavTab.home, NavTab.catalog, NavTab.shift, NavTab.profile];
const _admin = [NavTab.home, NavTab.catalog, NavTab.admin, NavTab.profile];

void main() {
  setUp(() {
    Services.reservations = _NoBookings();
    Services.auth = _Auth(true);
  });

  testWidgets('each account gets the tabs of its own role, also after others',
      (t) async {
    await _signIn(t, _user('a', 'admin'));
    expect(_shown(t), _admin);
    // admins start on the Admin tab
    expect(find.text('page admin'), findsOneWidget);

    await _signIn(t, _user('s', 'student'));
    expect(_shown(t), _student);
    expect(find.text('page home'), findsOneWidget);

    await _signIn(t, _user('w', 'staff'));
    expect(_shown(t), _staff);
    await t.tap(find.byKey(const ValueKey('nav-shift')));
    await t.pumpAndSettle();
    expect(find.text('page shift'), findsOneWidget);

    // signed out on the staff tab, signed in as a student
    await _signIn(t, _user('s2', 'student'));
    expect(_shown(t), _student);
    expect(find.text('page home'), findsOneWidget);
    expect(find.text('page shift'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('staff whose access was removed are told and signed out',
      (t) async {
    final auth = _Auth(false);
    Services.auth = auth;
    var signedOut = 0;
    await _signIn(t, _user('w', 'staff'), onAccessLost: () async => signedOut++);
    expect(auth.probed, ['w']);
    expect(find.text('Access removed'), findsOneWidget);
    expect(signedOut, 0); // only after they read it
    await t.tap(find.text('Sign out'));
    await t.pumpAndSettle();
    expect(signedOut, 1);
  });

  testWidgets('a working staff member, an admin and a student see no warning',
      (t) async {
    final auth = _Auth(true);
    Services.auth = auth;
    await _signIn(t, _user('w', 'staff'));
    await _signIn(t, _user('a', 'admin'));
    expect(find.text('Access removed'), findsNothing);
    // a student is never probed
    await _signIn(t, _user('s', 'student'));
    expect(auth.probed, ['w', 'a']);
    expect(find.text('Access removed'), findsNothing);
  });

  testWidgets('Arabic labels of the role tabs', (t) async {
    await _signIn(t, _user('s', 'student'), locale: const Locale('ar'));
    expect(find.text('إعاراتي'), findsOneWidget);
    expect(find.text('ورديتي'), findsNothing);
    expect(find.text('إدارة'), findsNothing);
    await _signIn(t, _user('w', 'staff'), locale: const Locale('ar'));
    expect(find.text('ورديتي'), findsOneWidget);
    expect(find.text('إدارة'), findsNothing);
    await _signIn(t, _user('a', 'admin'), locale: const Locale('ar'));
    expect(find.text('إدارة'), findsOneWidget);
    expect(find.text('ورديتي'), findsNothing);
  });
}
