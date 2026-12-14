import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/services.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/reservation.dart';
import '../widgets/bottom_nav_bar.dart';
import 'catalog_screen.dart';
import 'home_tab.dart';
import 'my_loans_screen.dart';
import 'profile_screen.dart';
import 'scan_flow.dart';
import 'admin_screen.dart';
import 'staff/staff_dashboard_screen.dart';

/// Main shell: Home, Catalog, My loans and Profile (plus Staff for staff
/// accounts) behind a floating navigation bar whose centre button opens the
/// QR scanner. It also keeps the reminders in step with the bookings (F6-5 to
/// F6-7) and marks bookings that missed their pickup as expired (F6-3).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.user});

  final AppUser user;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  StreamSubscription<List<Reservation>>? _sub;
  List<Reservation> _latest = const [];
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    Services.reminders.init().catchError((_) {});
    _sub = Services.reservations.watchMine(widget.user.uid).listen((list) {
      _latest = list;
      _refresh();
    }, onError: (_) {});
    Services.locale.addListener(_refresh);
    // Re-check every few minutes so the 21:00 deadline is noticed while the
    // app stays open.
    _tick = Timer.periodic(const Duration(minutes: 5), (_) => _refresh());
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

  @override
  Widget build(BuildContext context) {
    final staff = widget.user.isStaff;
    final pages = [
      HomeTab(user: widget.user),
      CatalogScreen(user: widget.user),
      MyLoansScreen(user: widget.user),
      ProfileScreen(user: widget.user),
      if (staff) StaffDashboardScreen(user: widget.user),
      if (widget.user.isAdmin) AdminScreen(user: widget.user),
    ];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (_tab == 0 || _tab == 3)
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(index: _tab, children: pages),
        bottomNavigationBar: BottomNavBar(
          index: _tab,
          staff: staff,
          admin: widget.user.isAdmin,
          onSelect: (i) => setState(() => _tab = i),
          onScan: () => openScanFlow(context, widget.user),
        ),
      ),
    );
  }
}
