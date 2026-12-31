import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/favorites_rules.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/catalog.dart';
import '../models/favorite.dart';
import '../theme/app_colors.dart';
import '../widgets/catalog_builder.dart';
import '../widgets/status_badge.dart';
import '../widgets/favorite_button.dart';
import '../widgets/messages.dart';
import '../widgets/skeleton.dart';
import 'model_details_screen.dart';

/// F11-2, F11-7 (S-24): the student's favourite models with the units free
/// now. Live: it follows both the favourites and the catalog. Each model that
/// is not available has the "notify me" switch, which can be switched off
/// here by hand.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.favoritesTitle)),
      body: ListenableBuilder(
        listenable: Services.favorites,
        builder: (context, _) {
          final items = Services.favorites.items;
          if (Services.favorites.loaded && items.isEmpty) {
            return EmptyState(
                icon: Icons.favorite_border_rounded,
                message: '${l.favoritesEmpty}\n${l.favoritesEmptyHint}');
          }
          return CatalogBuilder(
            loading: const Padding(
              padding: EdgeInsets.all(20),
              child: SkeletonList(count: 3, itemHeight: 96),
            ),
            builder: (context, catalog) => ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                  20, 8, 20, MediaQuery.paddingOf(context).bottom + 28),
              children: [
                Text(l.favoritesCount(items.length, FavoritesRules.maxFavorites),
                    style: const TextStyle(
                        color: AppColors.muted, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                for (final f in items)
                  if (catalog.model(f.modelId) != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _FavoriteCard(
                          user: user,
                          favorite: f,
                          model: catalog.model(f.modelId)!,
                          free: catalog.free(f.modelId),
                          total: catalog.total(f.modelId)),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    required this.user,
    required this.favorite,
    required this.model,
    required this.free,
    required this.total,
  });

  final AppUser user;
  final Favorite favorite;
  final EquipmentModel model;
  final int free;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      key: Key('fav-card-${model.id}'),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ModelDetailsScreen(user: user, modelId: model.id),
        )),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(model.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 16)),
                        Text(model.specs,
                            style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        Text(l.favAvailableNow(free, total),
                            key: Key('fav-free-${model.id}'),
                            style: TextStyle(
                                color: freeColor(free, total),
                                fontWeight: FontWeight.w800,
                                fontSize: 13)),
                      ],
                    ),
                  ),
                  FavoriteButton(modelId: model.id, available: free > 0),
                ],
              ),
              if (free == 0) NotifySwitch(modelId: model.id),
            ],
          ),
        ),
      ),
    );
  }
}
