import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../theme/app_colors.dart';
import 'status_badge.dart';

/// Coloured badge for an item status: available, borrowed, in review, broken.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final ItemStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      ItemStatus.available => AppColors.available,
      ItemStatus.borrowed => AppColors.lowStock,
      ItemStatus.inReview => AppColors.violetOnTint,
      ItemStatus.broken => AppColors.unavailable,
    };
    return StatusBadge(label: status.label, color: color);
  }
}
