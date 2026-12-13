import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Big number with a caption, used in headers and on My loans.
/// On a violet header use [onDark]; [lime] highlights the chip.
class StatChip extends StatelessWidget {
  const StatChip({
    super.key,
    required this.value,
    required this.label,
    this.lime = false,
    this.onDark = true,
  });

  final String value;
  final String label;
  final bool lime;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final bg = lime
        ? AppColors.lime
        : onDark
            ? Colors.white.withValues(alpha: 0.16)
            : AppColors.surface;
    final fg = lime || !onDark ? AppColors.ink : Colors.white;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(value,
                style: TextStyle(
                    color: fg, fontSize: 22, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 2),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color: fg.withValues(alpha: lime || !onDark ? 0.8 : 0.92),
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
