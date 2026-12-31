import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../widgets/cart_button.dart';
import 'favorites_screen.dart';
import '../models/catalog.dart';
import '../models/localized_text.dart';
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
  static const _all = 'all';
  static const _freeNow = 'free';

  final _search = TextEditingController();
  String _filter = _all;
  bool _freeOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Filter chips. Keys are stable (not translated); labels follow the language.
  List<FilterOption> _options(Catalog catalog) {
    final l = context.l10n;
    final lang = context.lang;
    final all = FilterOption(_all, l.filterAll);
    final free = FilterOption(_freeNow, l.filterFreeNow);
    if (widget.categoryId == null) {
      return [
        all,
        for (final c in catalog.categories)
          FilterOption('cat:${c.id}', c.name.of(lang)),
        free,
      ];
    }
    final models = catalog.modelsOf(widget.categoryId!);
    if (widget.categoryId == 'laptops') {
      final gpu = models
          .expand((m) => m.tags)
          .where((t) => t.en == 'AI / GPU')
          .firstOrNull;
      return [
        all,
        FilterOption('tag:AI / GPU', gpu?.of(lang) ?? 'AI / GPU'),
        FilterOption('os:mac', l.filterMacos),
        FilterOption('os:win', l.filterWindows),
        FilterOption('os:linux', l.filterLinux),
        free,
      ];
    }
    final tags = <String, LText>{
      for (final m in models)
        for (final t in m.tags) t.en: t,
    };
    return [
      all,
      for (final t in tags.values.take(4))
        FilterOption('tag:${t.en}', t.of(lang)),
      free,
    ];
  }

  bool _matchesFilter(Catalog catalog, EquipmentModel m) {
    if (_filter == _all) return true;
    if (_filter.startsWith('os:')) return m.os == _filter.substring(3);
    if (_filter.startsWith('tag:')) {
      final tag = _filter.substring(4);
      return m.tags.any((t) => t.en == tag);
    }
    if (_filter.startsWith('cat:')) return m.categoryId == _filter.substring(4);
    return true;
  }

  List<EquipmentModel> _visible(Catalog catalog) {
    final base = widget.categoryId == null
        ? catalog.models
        : catalog.modelsOf(widget.categoryId!);
    final q = _search.text.trim().toLowerCase();
    final lang = context.lang;
    return base.where((m) {
      if (!_matchesFilter(catalog, m)) return false;
      if (_freeOnly && catalog.free(m.id) == 0) return false;
      if (q.isEmpty) return true;
      return m.name.toLowerCase().contains(q) ||
          m.specs.toLowerCase().contains(q) ||
          m.tags.any((t) =>
              t.of(lang).toLowerCase().contains(q) ||
              t.en.toLowerCase().contains(q));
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
    final content = SafeArea(
      bottom: false,
      child: CatalogBuilder(
        loading: _page(
          title: widget.categoryId == null
              ? context.l10n.catalogTitle
              : context.l10n.loadingTitle,
          subtitle: '',
          chips: [FilterOption(_all, context.l10n.filterAll)],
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
            title: category?.name.of(context.lang) ?? context.l10n.catalogTitle,
            subtitle:
                '${context.l10n.modelsCount(scope.length)} · ${context.l10n.unitsCount(units)} · ${context.l10n.freeNowCount(free)}',
            chips: _options(catalog),
            body: visible.isEmpty
                ? Padding(
                    padding: const EdgeInsetsDirectional.only(top: 40),
                    child: EmptyState(
                      icon: Icons.search_off_rounded,
                      message: context.l10n.noMatches,
                      actionLabel: context.l10n.clearFilters,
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
    // Pushed as its own page (from Home) it has to paint its own background.
    if (widget.embedded) return content;
    return Material(
        color: Theme.of(context).scaffoldBackgroundColor, child: content);
  }

  Widget _page({
    required String title,
    required String subtitle,
    required List<FilterOption> chips,
    required Widget body,
  }) {
    final selected = {_filter, if (_freeOnly) _freeNow};
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: EdgeInsetsDirectional.only(bottom: widget.embedded ? 130 : 32),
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
                      child: Tooltip(
                        message: context.l10n.back,
                        child: const SizedBox.square(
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
                if (!widget.user.isStaff) ...[
                  const SizedBox(width: 12),
                  IconButton(
                    key: const Key('open-favorites'),
                    tooltip: context.l10n.favoritesTitle,
                    icon: const Icon(Icons.favorite_border_rounded),
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => FavoritesScreen(user: widget.user))),
                  ),
                  CartButton(user: widget.user, onDark: false),
                ],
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
                hintText: context.l10n.searchByHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: context.l10n.clearSearch,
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
