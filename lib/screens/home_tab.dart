import 'package:flutter/material.dart';

import '../app/services.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/catalog.dart';
import '../models/reservation.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/availability_banners.dart';
import '../widgets/cart_button.dart';
import '../widgets/chat_button.dart';
import '../widgets/catalog_builder.dart';
import '../widgets/category_tile.dart';
import '../widgets/equipment_card.dart';
import '../widgets/messages.dart';
import '../widgets/skeleton.dart';
import '../widgets/stat_chip.dart';
import 'catalog_screen.dart';
import 'model_details_screen.dart';

/// Home: teal header with greeting, search and stats; categories grid;
/// available laptops; kits and boards.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.user, this.loansStream});

  final AppUser user;

  /// The student's loans; defaults to the live Firestore stream.
  final Stream<List<Reservation>>? loansStream;

  static String _greeting(AppLocalizations l) {
    final h = DateTime.now().hour;
    if (h < 12) return l.greetingMorning;
    if (h < 18) return l.greetingAfternoon;
    return l.greetingEvening;
  }

  void _openModel(BuildContext context, EquipmentModel m) =>
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ModelDetailsScreen(user: user, modelId: m.id),
      ));

  void _openCatalog(BuildContext context,
          {String? categoryId, bool search = false}) =>
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => CatalogScreen(
          user: user,
          categoryId: categoryId,
          autofocusSearch: search,
          embedded: false,
        ),
      ));

  @override
  Widget build(BuildContext context) {
    return CatalogBuilder(
      loading: _Shell(
        user: user,
        loansStream: loansStream,
        greeting: _greeting(context.l10n),
        searchHint: context.l10n.searchHintLoading,
        free: null,
        branches: null,
        onSearch: () {},
        onNotifications: () {},
        child: const Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: SkeletonList(count: 4, itemHeight: 110),
        ),
      ),
      builder: (context, catalog) {
        final laptops = catalog.modelsOf('laptops');
        final availableLaptops =
            laptops.where((m) => catalog.free(m.id) > 0).toList();
        const kitIds = [
          'arduino-uno-kit',
          'raspberry-pi-5',
          'esp32-iot-kit',
          'oscilloscope',
          'sensor-pack-37',
          'multimeter',
        ];
        final kits = [
          for (final id in kitIds)
            if (catalog.model(id) != null) catalog.model(id)!,
        ];
        return _Shell(
          user: user,
          loansStream: loansStream,
          greeting: _greeting(context.l10n),
          searchHint: context.l10n.searchHint(catalog.totalUnits),
          free: catalog.freeNow,
          branches: catalog.branches.length,
          onSearch: () => _openCatalog(context, search: true),
          onNotifications: () =>
              showMessage(context, context.l10n.noNotifications),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AvailabilityBanners(user: user, catalog: catalog),
                _SectionTitle(context.l10n.categoriesTitle),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.92,
                  children: [
                    for (final c in catalog.categories)
                      CategoryTile(
                        category: c,
                        units: catalog.categoryUnits(c.id),
                        models: catalog.modelsOf(c.id).length,
                        onTap: () => _openCatalog(context, categoryId: c.id),
                      ),
                  ],
                ),
                if (availableLaptops.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                          child: _SectionTitle(context.l10n.laptopsAvailable)),
                      TextButton(
                        onPressed: () =>
                            _openCatalog(context, categoryId: 'laptops'),
                        child: Text(context.l10n
                            .seeAll(context.l10n.modelsCount(laptops.length))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 226,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      itemCount: availableLaptops.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) {
                        final m = availableLaptops[i];
                        return EquipmentCard(
                          model: m,
                          category: catalog.category(m.categoryId),
                          free: catalog.free(m.id),
                          total: catalog.total(m.id),
                          onTap: () => _openModel(context, m),
                        );
                      },
                    ),
                  ),
                ],
                if (kits.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  _SectionTitle(context.l10n.kitsBoards),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: kits.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      mainAxisExtent: 78,
                    ),
                    itemBuilder: (context, i) {
                      final m = kits[i];
                      return EquipmentCompactCard(
                        model: m,
                        category: catalog.category(m.categoryId),
                        free: catalog.free(m.id),
                        total: catalog.total(m.id),
                        onTap: () => _openModel(context, m),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800));
}

/// Scrollable page with the violet header on top of [child].
class _Shell extends StatelessWidget {
  const _Shell({
    required this.user,
    required this.loansStream,
    required this.greeting,
    required this.searchHint,
    required this.free,
    required this.branches,
    required this.onSearch,
    required this.onNotifications,
    required this.child,
  });

  final AppUser user;
  final Stream<List<Reservation>>? loansStream;
  final String greeting;
  final String searchHint;
  final int? free;
  final int? branches;
  final VoidCallback onSearch;
  final VoidCallback onNotifications;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 130),
      children: [
        Container(
          padding: EdgeInsets.fromLTRB(
              20, MediaQuery.paddingOf(context).top + 16, 20, 24),
          decoration: const BoxDecoration(
            color: AppColors.teal,
            borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(AppTheme.headerRadius)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(greeting,
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w600)),
                        Text(context.l10n.hiUser(user.firstName),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  if (!user.isStaff) ...[
                    ChatButton(user: user),
                    const SizedBox(width: 8),
                    CartButton(user: user),
                    const SizedBox(width: 8),
                  ],
                  Semantics(
                    button: true,
                    label: context.l10n.notifications,
                    child: Material(
                      color: AppColors.tealDark,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onNotifications,
                        child: const SizedBox.square(
                          dimension: 48,
                          child: Icon(Icons.notifications_none_rounded,
                              color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Semantics(
                button: true,
                label: searchHint,
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: onSearch,
                    child: Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded,
                              color: AppColors.muted),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(searchHint,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: AppColors.muted,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<Reservation>>(
                stream: user.isStaff
                    ? null
                    : loansStream ?? Services.reservations.watchMine(user.uid),
                builder: (context, loans) {
                  final active =
                      loans.data?.where((l) => l.isActive).length ?? 0;
                  return Row(
                    children: [
                      Expanded(
                          child: StatChip(
                              value: free?.toString() ?? '–',
                              label: context.l10n.statAvailableNow)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: StatChip(
                              value: branches?.toString() ?? '–',
                              label: context.l10n.statLabBranches)),
                      if (!user.isStaff) ...[
                        const SizedBox(width: 10),
                        Expanded(
                            child: StatChip(
                                value: '$active',
                                label: context.l10n.statYourLoans,
                                lime: true)),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}
