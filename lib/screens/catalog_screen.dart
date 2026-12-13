import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/catalog.dart';
import '../theme/app_colors.dart';
import '../widgets/catalog_builder.dart';
import '../widgets/equipment_card.dart';
import '../widgets/filter_chip_bar.dart';
import '../widgets/messages.dart';
import '../widgets/skeleton.dart';
import 'model_details_screen.dart';

/// Catalog of models. With [categoryId] it shows one category (e.g. Laptops),
/// without it the whole catalog. [embedded] is true inside the tab shell,
/// where the floating nav bar needs bottom space and there is no back button.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    required this.user,
    this.categoryId,
    this.autofocusSearch = false,
    this.embedded = true,
  });

  final AppUser user;
  final String? categoryId;
  final bool autofocusSearch;
  final bool embedded;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  static const _all = 'All';
  static const _freeNow = 'Free now';

  final _search = TextEditingController();
  String _filter = _all;
  bool _freeOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<String> _options(Catalog catalog) {
    if (widget.categoryId == null) {
      return [_all, ...catalog.categories.map((c) => c.name), _freeNow];
    }
    if (widget.categoryId == 'laptops') {
      return [_all, 'AI / GPU', 'macOS', 'Windows', 'Linux', _freeNow];
    }
    final tags = <String>{
      for (final m in catalog.modelsOf(widget.categoryId!)) ...m.tags,
    };
    return [_all, ...tags.take(4), _freeNow];
  }

  bool _matchesFilter(Catalog catalog, EquipmentModel m) {
    switch (_filter) {
      case _all:
        return true;
      case 'macOS':
        return m.os == 'mac';
      case 'Windows':
        return m.os == 'win';
      case 'Linux':
        return m.os == 'linux';
      default:
        if (m.tags.contains(_filter)) return true;
        return catalog.category(m.categoryId)?.name == _filter;
    }
  }

  List<EquipmentModel> _visible(Catalog catalog) {
    final base = widget.categoryId == null
        ? catalog.models
        : catalog.modelsOf(widget.categoryId!);
    final q = _search.text.trim().toLowerCase();
    return base.where((m) {
      if (!_matchesFilter(catalog, m)) return false;
      if (_freeOnly && catalog.free(m.id) == 0) return false;
      if (q.isEmpty) return true;
      return m.name.toLowerCase().contains(q) ||
          m.specs.toLowerCase().contains(q) ||
          m.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  void _onChip(String label) => setState(() {
        if (label == _freeNow) {
          _freeOnly = !_freeOnly;
        } else {
          _filter = label == _filter ? _all : label;
        }
      });

  void _clear() => setState(() {
        _filter = _all;
        _freeOnly = false;
        _search.clear();
      });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: CatalogBuilder(
        loading: _page(
          title: widget.categoryId == null ? 'Catalog' : 'Loading…',
          subtitle: '',
          chips: const [_all],
          body: const SkeletonList(count: 6),
        ),
        builder: (context, catalog) {
          final category = widget.categoryId == null
              ? null
              : catalog.category(widget.categoryId!);
          final scope = widget.categoryId == null
              ? catalog.models
              : catalog.modelsOf(widget.categoryId!);
          final units = scope.fold(0, (n, m) => n + catalog.total(m.id));
          final free = scope.fold(0, (n, m) => n + catalog.free(m.id));
          final visible = _visible(catalog);
          return _page(
            title: category?.name ?? 'Catalog',
            subtitle: '${scope.length} models · $units units · $free free now',
            chips: _options(catalog),
            body: visible.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: EmptyState(
                      icon: Icons.search_off_rounded,
                      message: 'No models match your search or filters.',
                      actionLabel: 'Clear filters',
                      onAction: _clear,
                    ),
                  )
                : Column(
                    children: [
                      for (final m in visible)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: EquipmentRow(
                            model: m,
                            category: catalog.category(m.categoryId),
                            free: catalog.free(m.id),
                            total: catalog.total(m.id),
                            onTap: () =>
                                Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => ModelDetailsScreen(
                                  user: widget.user, modelId: m.id),
                            )),
                          ),
                        ),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Widget _page({
    required String title,
    required String subtitle,
    required List<String> chips,
    required Widget body,
  }) {
    final selected = {_filter, if (_freeOnly) _freeNow};
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: EdgeInsets.only(bottom: widget.embedded ? 130 : 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(
              children: [
                if (!widget.embedded) ...[
                  Material(
                    color: AppColors.surface,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).maybePop(),
                      child: const Tooltip(
                        message: 'Back',
                        child: SizedBox.square(
                          dimension: 48,
                          child: Icon(Icons.arrow_back_rounded),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 26, fontWeight: FontWeight.w800)),
                      if (subtitle.isNotEmpty)
                        Text(subtitle,
                            style: const TextStyle(
                                color: AppColors.muted,
                                fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: TextField(
              controller: _search,
              autofocus: widget.autofocusSearch,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search by name, spec or tag',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(_search.clear),
                      ),
              ),
            ),
          ),
          FilterChipBar(options: chips, selected: selected, onTap: _onChip),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: body,
          ),
        ],
      ),
    );
  }
}
