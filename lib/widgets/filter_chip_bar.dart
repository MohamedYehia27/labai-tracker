import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// One filter chip: a stable [key] for logic and a translated [label].
class FilterOption {
  const FilterOption(this.key, this.label);

  final String key;
  final String label;
}

/// Horizontal scrolling filter chips. Selected chips are dark with lime text.
class FilterChipBar extends StatelessWidget {
  const FilterChipBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onTap,
    this.padding = const EdgeInsetsDirectional.symmetric(horizontal: 20),
  });

  final List<FilterOption> options;
  final Set<String> selected;
  final ValueChanged<String> onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final option = options[i];
          final label = option.label;
          final on = selected.contains(option.key);
          return Semantics(
            button: true,
            selected: on,
            child: Material(
              color: on ? AppColors.ink : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onTap(option.key),
                child: Container(
                  constraints: const BoxConstraints(minWidth: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: on ? null : Border.all(color: AppColors.outline),
                  ),
                  child: Text(label,
                      style: TextStyle(
                          color: on ? AppColors.sand : AppColors.ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 13)),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
