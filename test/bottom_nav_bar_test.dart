import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/l10n/app_localizations.dart';
import 'package:labai_tracker/widgets/bottom_nav_bar.dart';

Future<void> _pump(WidgetTester t, List<NavTab> tabs, double width,
    {Locale locale = const Locale('en')}) async {
  t.view.physicalSize = Size(width, 800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      bottomNavigationBar: BottomNavBar(
          tabs: tabs, current: NavTab.home, onSelect: (_) {}, onScan: () {}),
    ),
  ));
  await t.pumpAndSettle();
}

void _expectAllVisible(WidgetTester t, List<NavTab> tabs, double width) {
  final scan = t.getRect(find.byKey(const ValueKey('nav-scan')));
  expect((scan.center.dx - width / 2).abs() < 0.5, isTrue,
      reason: 'scan button must be centred');
  for (final tab in tabs) {
    final f = find.byKey(ValueKey('nav-${tab.name}'));
    expect(f, findsOneWidget, reason: tab.name);
    final r = t.getRect(f);
    expect(r.left >= 0 && r.right <= width, isTrue, reason: '$tab on screen');
    expect(r.overlaps(scan), isFalse, reason: '$tab not covered by scan');
    expect(r.width, greaterThan(30), reason: '$tab wide enough');
  }
  expect(t.takeException(), isNull);
}

void main() {
  final roles = {
    'student': (navTabsFor(staff: false, admin: false),
        [NavTab.home, NavTab.catalog, NavTab.myLoans, NavTab.profile]),
    'staff': (navTabsFor(staff: true, admin: false),
        [NavTab.home, NavTab.catalog, NavTab.staff, NavTab.profile]),
    'admin': (navTabsFor(staff: true, admin: true),
        [NavTab.home, NavTab.catalog, NavTab.staff, NavTab.admin, NavTab.profile]),
  };

  for (final e in roles.entries) {
    final (tabs, expected) = e.value;
    test('${e.key}: tab list', () => expect(tabs, expected));
    for (final width in [320.0, 360.0, 412.0]) {
      testWidgets('${e.key}: all tabs visible, scan centred, width $width',
          (t) async {
        await _pump(t, tabs, width);
        for (final other in NavTab.values.where((x) => !tabs.contains(x))) {
          expect(find.byKey(ValueKey('nav-${other.name}')), findsNothing);
        }
        _expectAllVisible(t, tabs, width);
      });
    }
  }

  for (final code in ['ar', 'he']) {
    testWidgets('admin in $code on a small screen', (t) async {
      await _pump(t, roles['admin']!.$1, 320, locale: Locale(code));
      _expectAllVisible(t, roles['admin']!.$1, 320);
    });
  }
}
