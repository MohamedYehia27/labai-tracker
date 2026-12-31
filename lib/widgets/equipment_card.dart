import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

import '../models/catalog.dart';
import '../theme/app_colors.dart';
import 'category_visuals.dart';
import 'favorite_button.dart';
import 'status_badge.dart';

/// "6 of 8 free", coloured by availability.
class FreeLabel extends StatelessWidget {
  const FreeLabel({super.key, required this.free, required this.total, this.size = 12});

  final int free;
  final int total;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(context.l10n.freeOf(free, total),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
            color: freeColor(free, total),
            fontWeight: FontWeight.w800,
            fontSize: size));
  }
}

String _semantics(BuildContext context, EquipmentModel m, int free, int total) =>
    '${m.name}, ${m.specs}, ${context.l10n.freeOf(free, total)}';

/// Vertical card for horizontal lists: colored tile with illustration, name,
/// spec line and the free count.
class EquipmentCard extends StatelessWidget {
  const EquipmentCard({
    super.key,
    required this.model,
    required this.category,
    required this.free,
    required this.total,
    required this.onTap,
    this.width = 168,
  });

  final EquipmentModel model;
  final EquipmentCategory? category;
  final int free;
  final int total;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final color = category.color;
    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        label: _semantics(context, model, free, total),
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 96,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: category.tintColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: EquipmentIllustration(
                      iconKey: category?.iconKey ?? 'board',
                      color: color,
                      size: 72,
                      imageUrl: model.imageUrl,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(model.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 14, height: 1.2)),
                  const SizedBox(height: 2),
                  Text(model.specs,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  FreeLabel(free: free, total: total),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact card for 2-column grids: small tile, name and free count.
class EquipmentCompactCard extends StatelessWidget {
  const EquipmentCompactCard({
    super.key,
    required this.model,
    required this.category,
    required this.free,
    required this.total,
    required this.onTap,
  });

  final EquipmentModel model;
  final EquipmentCategory? category;
  final int free;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = category.color;
    return Semantics(
      button: true,
      label: _semantics(context, model, free, total),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: category.tintColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: EquipmentIllustration(
                    iconKey: category?.iconKey ?? 'board',
                    color: color,
                    size: 36,
                    imageUrl: model.imageUrl,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(model.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 13, height: 1.2)),
                      const SizedBox(height: 2),
                      FreeLabel(free: free, total: total, size: 11),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Catalog list row: 64 px tile, name, specs, tag pill and a big free count.
class EquipmentRow extends StatelessWidget {
  const EquipmentRow({
    super.key,
    required this.model,
    required this.category,
    required this.free,
    required this.total,
    required this.onTap,
  });

  final EquipmentModel model;
  final EquipmentCategory? category;
  final int free;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = category.color;
    final status = freeColor(free, total);
    return Semantics(
      button: true,
      label: _semantics(context, model, free, total),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: category.tintColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: EquipmentIllustration(
                    iconKey: category?.iconKey ?? 'board',
                    color: color,
                    size: 48,
                    imageUrl: model.imageUrl,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(model.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15, height: 1.2)),
                      const SizedBox(height: 2),
                      Text(model.specs,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                      if (model.tags.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        StatusBadge(
                            label: model.tags.first.of(context.lang),
                            color: AppColors.teal,
                            foreground: AppColors.onTint),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                FavoriteButton(modelId: model.id, available: free > 0),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$free',
                        style: TextStyle(
                            color: status,
                            fontWeight: FontWeight.w800,
                            fontSize: 26,
                            height: 1)),
                    Text(context.l10n.ofTotalFree(total),
                        style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
