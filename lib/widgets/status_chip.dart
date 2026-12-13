import 'package:flutter/material.dart';

import '../models/enums.dart';

/// Colored chip for an item status: available, borrowed, in review, broken.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final ItemStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      ItemStatus.available => Colors.green.shade700,
      ItemStatus.borrowed => Colors.orange.shade800,
      ItemStatus.inReview => Colors.blue.shade700,
      ItemStatus.broken => Colors.red.shade700,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        status.label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
