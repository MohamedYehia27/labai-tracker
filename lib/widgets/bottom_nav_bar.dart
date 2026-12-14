import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

import '../theme/app_colors.dart';

/// Floating dark navigation bar with a raised coral QR-scan button in the
/// centre. Tabs: Home, Catalog, [scan], My loans, Profile.
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onScan,
    this.staff = false,
    this.admin = false,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onScan;

  /// Staff get one more tab (index 4) before Profile.
  final bool staff;

  /// Admins get one more tab (index 5) after Staff.
  final bool admin;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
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
                    _Item(
                        icon: Icons.home_outlined,
                        label: context.l10n.navHome,
                        on: index == 0,
                        onTap: () => onSelect(0)),
                    _Item(
                        icon: Icons.grid_view_outlined,
                        label: context.l10n.navCatalog,
                        on: index == 1,
                        onTap: () => onSelect(1)),
                    const Expanded(child: SizedBox()),
                    _Item(
                        icon: Icons.assignment_outlined,
                        label: context.l10n.navMyLoans,
                        on: index == 2,
                        onTap: () => onSelect(2)),
                    if (staff)
                      _Item(
                          icon: Icons.badge_outlined,
                          label: context.l10n.navStaff,
                          on: index == 4,
                          onTap: () => onSelect(4)),
                    if (admin)
                      _Item(
                          icon: Icons.admin_panel_settings_outlined,
                          label: context.l10n.navAdmin,
                          on: index == 5,
                          onTap: () => onSelect(5)),
                    _Item(
                        icon: Icons.person_outline,
                        label: context.l10n.navProfile,
                        on: index == 3,
                        onTap: () => onSelect(3)),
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
                      customBorder: const CircleBorder(),
                      onTap: onScan,
                      child: const SizedBox.square(
                        dimension: 64,
                        child: Icon(Icons.qr_code_scanner,
                            color: Colors.white, size: 30),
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
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: color, fontSize: 11, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}
