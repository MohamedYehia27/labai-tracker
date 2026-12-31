import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Colour for "X of Y free": none free = red, 25% or less = orange, else green.
Color freeColor(int free, int total) {
  if (free <= 0) return AppColors.unavailable;
  if (total > 0 && free / total <= 0.25) return AppColors.lowStock;
  return AppColors.available;
}

/// Small pill with a status label. [filled] uses a solid background.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.filled = false,
    this.foreground,
  });

  final String label;
  final Color color;
  final bool filled;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final fg = foreground ?? (filled ? AppColors.ink : color);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}
