import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

import '../theme/app_colors.dart';

/// The tabs the bar can show.
enum NavTab { home, catalog, myLoans, staff, admin, profile }

/// Tabs for each role, in display order. The first two sit left of the scan
/// button, the rest right of it.
List<NavTab> navTabsFor({required bool staff, required bool admin}) {
  if (admin) {
    return const [NavTab.home, NavTab.catalog, NavTab.staff, NavTab.admin, NavTab.profile];
  }
  if (staff) {
    return const [NavTab.home, NavTab.catalog, NavTab.staff, NavTab.profile];
  }
  return const [NavTab.home, NavTab.catalog, NavTab.myLoans, NavTab.profile];
}

/// Floating dark navigation bar with a raised coral QR-scan button in the
/// exact centre. Two tabs sit before the button and the rest after it; the
/// two halves are equally wide, so the button never covers a tab.
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.tabs,
    required this.current,
    required this.onSelect,
    required this.onScan,
  });

  final List<NavTab> tabs;
  final NavTab current;
  final ValueChanged<NavTab> onSelect;
  final VoidCallback onScan;

  static const double _button = 58;

  (IconData, String) _look(BuildContext context, NavTab t) {
    final l = context.l10n;
    switch (t) {
      case NavTab.home:
        return (Icons.home_outlined, l.navHome);
      case NavTab.catalog:
        return (Icons.grid_view_outlined, l.navCatalog);
      case NavTab.myLoans:
        return (Icons.assignment_outlined, l.navMyLoans);
      case NavTab.staff:
        return (Icons.badge_outlined, l.navStaff);
      case NavTab.admin:
        return (Icons.admin_panel_settings_outlined, l.navAdmin);
      case NavTab.profile:
        return (Icons.person_outline, l.navProfile);
    }
  }

  Widget _item(BuildContext context, NavTab t) {
    final (icon, label) = _look(context, t);
    return _Item(
        key: ValueKey('nav-${t.name}'),
        icon: icon,
        label: label,
        on: current == t,
        onTap: () => onSelect(t));
  }

  @override
  Widget build(BuildContext context) {
    final before = tabs.take(2).toList();
    final after = tabs.skip(2).toList();
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
        child: SizedBox(
          height: 78,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.ink.withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(children: [
                        for (final t in before) _item(context, t),
                      ]),
                    ),
                    const SizedBox(width: _button + 4),
                    Expanded(
                      child: Row(children: [
                        for (final t in after) _item(context, t),
                      ]),
                    ),
                  ],
                ),
              ),
              PositionedDirectional(
                top: 0,
                child: Semantics(
                  button: true,
                  label: context.l10n.scanQr,
                  child: Material(
                    color: AppColors.terracotta,
                    shape: const CircleBorder(
                        side: BorderSide(color: AppColors.background, width: 4)),
                    child: InkWell(
                      key: const ValueKey('nav-scan'),
                      customBorder: const CircleBorder(),
                      onTap: onScan,
                      child: const SizedBox.square(
                        dimension: _button,
                        child: Icon(Icons.qr_code_scanner,
                            color: Colors.white, size: 28),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    super.key,
    required this.icon,
    required this.label,
    required this.on,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = on ? AppColors.sand : Colors.white.withValues(alpha: 0.78);
    return Expanded(
      child: Semantics(
        button: true,
        selected: on,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 3),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label,
                      maxLines: 1,
                      style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
