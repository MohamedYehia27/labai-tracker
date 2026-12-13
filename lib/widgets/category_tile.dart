import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

import '../models/catalog.dart';
import '../theme/app_colors.dart';
import 'category_visuals.dart';

/// Home grid tile: coloured icon square, category name, "42 · 9 models".
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.category,
    required this.units,
    required this.models,
    required this.onTap,
  });

  final EquipmentCategory category;
  final int units;
  final int models;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = category.color;
    return Semantics(
      button: true,
      label:
          '${category.name.of(context.lang)}, ${context.l10n.unitsCount(units)}, ${context.l10n.modelsCount(models)}',
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: category.tintColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(categoryIcon(category.iconKey),
                      color: HSLColor.fromColor(color)
                          .withLightness(0.32)
                          .toColor()),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.name.of(context.lang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 14)),
                    Text('$units · ${context.l10n.modelsCount(models)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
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
