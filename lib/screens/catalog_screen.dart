import 'package:flutter/material.dart';

import '../app/services.dart';
import '../data/item_repository.dart';
import '../models/app_user.dart';
import '../models/enums.dart';
import '../models/item.dart';
import '../widgets/messages.dart';
import '../widgets/status_chip.dart';
import 'item_details_screen.dart';

/// S-3, feature F1 (FR-3): live catalog with search and filters.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _search = TextEditingController();
  late final Stream<CatalogData> _catalog = Services.items.watchCatalog();
  String _query = '';
  ItemCategory? _category;
  bool _availableOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Item> _filter(List<Item> items) {
    final q = _query.trim().toLowerCase();
    return items.where((item) {
      final matchesText = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.code.toLowerCase().contains(q);
      final matchesCategory = _category == null || item.category == _category;
      final matchesStatus =
          !_availableOnly || item.status == ItemStatus.available;
      return matchesText && matchesCategory && matchesStatus;
    }).toList();
  }

  void _clearFilters() {
    _search.clear();
    setState(() {
      _query = '';
      _category = null;
      _availableOnly = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _search,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'חיפוש לפי שם או קוד',
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _categoryChip(null, 'הכל'),
              for (final c in ItemCategory.values) _categoryChip(c, c.label),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('זמינים בלבד'),
                selected: _availableOnly,
                onSelected: (v) => setState(() => _availableOnly = v),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<CatalogData>(
            stream: _catalog,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return EmptyState(
                  icon: Icons.cloud_off,
                  message: friendlyError(snapshot.error!),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final data = snapshot.data!;
              final items = _filter(data.items);
              return Column(
                children: [
                  if (data.fromCache)
                    Container(
                      width: double.infinity,
                      color: Theme.of(context).colorScheme.tertiaryContainer,
                      padding: const EdgeInsets.all(8),
                      child: const Text(
                        'אין חיבור: מוצג המלאי האחרון שנשמר, וייתכן שאינו מעודכן.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  Expanded(
                    child: items.isEmpty
                        ? EmptyState(
                            icon: Icons.search_off,
                            message: 'לא נמצאו פריטים',
                            actionLabel: 'ניקוי סינון',
                            onAction: _clearFilters,
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: items.length,
                            itemBuilder: (context, i) =>
                                _ItemTile(item: items[i], user: widget.user),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _categoryChip(ItemCategory? category, String label) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: _category == category,
          onSelected: (_) => setState(() => _category = category),
        ),
      );
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item, required this.user});

  final Item item;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(switch (item.category) {
          ItemCategory.kit => Icons.memory,
          ItemCategory.laptop => Icons.laptop,
          ItemCategory.workstation => Icons.desktop_windows,
        }),
        title: Text(item.name),
        subtitle: Text('${item.code} · ${item.category.label} · ${item.shelf}'),
        trailing: StatusChip(status: item.status),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ItemDetailsScreen(itemId: item.id, user: user),
        )),
      ),
    );
  }
}
