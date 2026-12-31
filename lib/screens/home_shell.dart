import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/services.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/reservation.dart';
import '../widgets/bottom_nav_bar.dart';
import 'catalog_screen.dart';
import 'chat_screen.dart';
import 'home_tab.dart';
import 'my_loans_screen.dart';
import 'profile_screen.dart';
import '../services/reminder_service.dart';
import 'model_details_screen.dart';
import 'scan_flow.dart';
import 'admin_screen.dart';
import 'staff/my_shift_screen.dart';

/// Main shell: the tabs of the account's role (see [navTabsFor]) behind a floating navigation bar whose centre button opens the
/// QR scanner. It also keeps the reminders in step with the bookings (F6-5 to
/// F6-7) and marks bookings that missed their pickup as expired (F6-3).
class HomeShell extends StatefulWidget {
  const HomeShell(
      {super.key, required this.user, this.pageBuilder, this.onAccessLost});

  /// The shell of one account. Its key holds the user and the role, so no tab
  /// or page is ever carried over to another account.
  static HomeShell forUser(AppUser user,
          {Widget Function(NavTab tab)? pageBuilder,
          Future<void> Function()? onAccessLost}) =>
      HomeShell(
          key: ValueKey('shell-${user.uid}-${user.role}'),
          user: user,
          pageBuilder: pageBuilder,
          onAccessLost: onAccessLost);

  final AppUser user;

  /// For tests: replaces the real tab pages.
  final Widget Function(NavTab tab)? pageBuilder;

  /// A staff member or admin whose access was removed or disabled is told and
  /// signed out. Defaults to [Services.signOut]; replaced in tests.
  final Future<void> Function()? onAccessLost;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  /// Admins start on the Admin tab.
  late NavTab _tab = widget.user.isAdmin ? NavTab.admin : NavTab.home;
  StreamSubscription<List<Reservation>>? _sub;
  List<Reservation> _latest = const [];
  Timer? _tick;
  bool _checking = false;

  /// Staff and admins: if the rules no longer accept this account, say so and
  /// sign out instead of showing "permission denied" on every screen.
  Future<void> _checkAccess() async {
    if (!widget.user.isStaff || _checking) return;
    _checking = true;
    try {
      if (await Services.auth.hasStaffAccess(widget.user.uid) || !mounted) {
        return;
      }
      final l = context.l10n;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: Text(l.accessLostTitle),
          content: Text(l.accessLostBody),
          actions: [
            FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.logoutAction)),
          ],
        ),
      );
      await (widget.onAccessLost ?? Services.signOut)();
    } finally {
      _checking = false;
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.pageBuilder == null) _startChat();
    if (!widget.user.isStaff) {
      Services.cart.attach(widget.user.uid);
      if (widget.pageBuilder == null) _startFavorites();
    }
    _checkAccess();
    Services.reminders.init().catchError((_) {});
    _sub = Services.reservations.watchMine(widget.user.uid).listen((list) {
      _latest = list;
      _refresh();
    }, onError: (_) {});
    Services.locale.addListener(_refresh);
    // Re-check every few minutes so the 21:00 deadline is noticed while the
    // app stays open.
    _tick = Timer.periodic(const Duration(minutes: 5), (_) {
      _refresh();
      _checkAccess();
    });
  }

  /// F11: favourites, the availability watcher and the tap on its
  /// notification (opens the model page).
  void _startFavorites() {
    Services.favorites.attach(widget.user.uid);
    Services.reminders.onPayload = _openPayload;
    Services.availability.start();
    Services.reminders
        .launchPayload()
        .then((p) {
          if (p != null) _openPayload(p);
        })
        .catchError((_) {});
  }

  /// F12-8: the badge and the notification of new chat messages.
  void _startChat() {
    Services.reminders.onPayload = _openPayload;
    Services.chatNotifier.start(widget.user);
  }

  void _openPayload(String payload) {
    if (payload.startsWith(ReminderService.chatPayloadPrefix)) {
      final uid = payload.substring(ReminderService.chatPayloadPrefix.length);
      Services.navigatorKey.currentState?.push(MaterialPageRoute(
          builder: (_) => ChatScreen(user: widget.user, studentUid: uid)));
      return;
    }
    if (!payload.startsWith(ReminderService.modelPayloadPrefix)) return;
    final id = payload.substring(ReminderService.modelPayloadPrefix.length);
    Services.navigatorKey.currentState?.push(MaterialPageRoute(
        builder: (_) => ModelDetailsScreen(user: widget.user, modelId: id)));
  }

  void _refresh() {
    if (!mounted) return;
    final lang = Services.locale.code;
    Services.reservations.expireStale(_latest);
    Services.reminders
        .sync(_latest, lookupAppLocalizations(Locale(lang)), lang)
        .catchError((_) {});
  }

  @override
  void dispose() {
    _sub?.cancel();
    _tick?.cancel();
    Services.locale.removeListener(_refresh);
    super.dispose();
  }

  Widget _page(NavTab t) {
    switch (t) {
      case NavTab.home:
        return HomeTab(user: widget.user);
      case NavTab.catalog:
        return CatalogScreen(user: widget.user);
      case NavTab.myLoans:
        return MyLoansScreen(user: widget.user);
      case NavTab.shift:
        return MyShiftScreen(user: widget.user);
      case NavTab.admin:
        return AdminScreen(user: widget.user);
      case NavTab.profile:
        return ProfileScreen(user: widget.user);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs =
        navTabsFor(staff: widget.user.isStaff, admin: widget.user.isAdmin);
    final dark = _tab == NavTab.home || _tab == NavTab.profile;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: tabs.indexOf(_tab),
          children: [
            for (final t in tabs) widget.pageBuilder?.call(t) ?? _page(t)
          ],
        ),
        bottomNavigationBar: BottomNavBar(
          tabs: tabs,
          current: _tab,
          onSelect: (t) => setState(() => _tab = t),
          onScan: () => openScanFlow(context, widget.user),
        ),
      ),
    );
  }
}
