import 'package:flutter/material.dart';

import '../app/favorites_controller.dart';
import '../app/services.dart';
import '../l10n/l10n.dart';
import '../domain/favorites_rules.dart';
import '../theme/app_colors.dart';
import 'messages.dart';
import 'notification_permission.dart';

/// F11-1: the heart. Adds the model to the favourites or removes it. Only
/// students have favourites; for everybody else it draws nothing. Adding a
/// model that is not available switches its alert on (F11-3).
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.modelId,
    required this.available,
    this.onDark = false,
  });

  final String modelId;

  /// True when at least one unit is free now.
  final bool available;

  /// True on the teal header.
  final bool onDark;

  Future<void> _tap(BuildContext context) async {
    final l = context.l10n;
    try {
      final result =
          await Services.favorites.toggle(modelId, available: available);
      if (!context.mounted) return;
      switch (result) {
        case FavoriteResult.full:
          showMessage(context, l.favLimitReached(FavoritesRules.maxFavorites),
              error: true);
        case FavoriteResult.added when !available:
          showMessage(context, l.favNotifyNote);
          await explainIfNotificationsBlocked(context);
        case FavoriteResult.added:
        case FavoriteResult.removed:
          break;
      }
    } catch (e) {
      if (context.mounted) showMessage(context, friendlyError(context, e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Services.favorites,
      builder: (context, _) {
        if (!Services.favorites.enabled) return const SizedBox.shrink();
        final fav = Services.favorites.isFavorite(modelId);
        final l = context.l10n;
        return Material(
          color: onDark ? AppColors.tealDark : Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            key: Key('favorite-$modelId'),
            customBorder: const CircleBorder(),
            onTap: () => _tap(context),
            child: Tooltip(
              message: fav ? l.favTooltipRemove : l.favTooltipAdd,
              child: SizedBox.square(
                dimension: 44,
                child: Icon(
                  fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: fav
                      ? AppColors.unavailable
                      : (onDark ? Colors.white : AppColors.ink),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// F11-3: the "notify me when available" switch of an unavailable model,
/// with the small line that says what will happen.
class NotifySwitch extends StatelessWidget {
  const NotifySwitch({super.key, required this.modelId});

  final String modelId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Services.favorites,
      builder: (context, _) {
        if (!Services.favorites.enabled) return const SizedBox.shrink();
        final l = context.l10n;
        final on = Services.favorites.alertOn(modelId);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              key: Key('notify-$modelId'),
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(l.favNotifySwitch,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              value: on,
              onChanged: (v) async {
                try {
                  final r = await Services.favorites.setNotify(modelId, v);
                  if (!context.mounted) return;
                  if (r == FavoriteResult.full) {
                    showMessage(
                        context, l.favLimitReached(FavoritesRules.maxFavorites),
                        error: true);
                  } else if (v) {
                    await explainIfNotificationsBlocked(context);
                  }
                } catch (e) {
                  if (context.mounted) {
                    showMessage(context, friendlyError(context, e), error: true);
                  }
                }
              },
            ),
            if (on)
              Text(l.favNotifyNote,
                  style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
          ],
        );
      },
    );
  }
}
