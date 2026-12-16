import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/app/services.dart';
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

AppUser _user(String uid, String role) =>
    AppUser(uid: uid, fullName: 'Test', studentNo: '', role: role);

Future<void> _signIn(WidgetTester t, AppUser user,
    {Locale locale = const Locale('en')}) async {
  await t.pumpWidget(MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLanguage.supportedLocales,
    home: HomeShell.forUser(user, pageBuilder: (tab) => Text('page ${tab.name}')),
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
  setUp(() => Services.reservations = _NoBookings());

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
