import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/app_user.dart';
import '../widgets/bottom_nav_bar.dart';
import 'catalog_screen.dart';
import 'home_tab.dart';
import 'my_loans_screen.dart';
import 'profile_screen.dart';
import 'scan_flow.dart';

/// Main shell: Home, Catalog, My loans and Profile behind a floating dark
/// navigation bar whose centre button opens the QR scanner.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.user});

  final AppUser user;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeTab(user: widget.user),
      CatalogScreen(user: widget.user),
      MyLoansScreen(user: widget.user),
      ProfileScreen(user: widget.user),
    ];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Violet header on Home and Profile: light status bar icons.
      value: (_tab == 0 || _tab == 3)
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(index: _tab, children: pages),
        bottomNavigationBar: BottomNavBar(
          index: _tab,
          onSelect: (i) => setState(() => _tab = i),
          onScan: () => openScanFlow(context, widget.user),
        ),
      ),
    );
  }
}
