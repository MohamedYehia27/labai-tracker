import 'package:flutter/material.dart';

import '../app/services.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/catalog.dart';
import '../screens/model_details_screen.dart';
import '../theme/app_colors.dart';

/// F11-6: on Home, a bar "[model] is available now" for each favourite that
/// became available (also while the app was closed). Tap opens the model;
/// the cross dismisses it. Works without the notification permission.
class AvailabilityBanners extends StatelessWidget {
  const AvailabilityBanners({super.key, required this.user, required this.catalog});

  final AppUser user;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    if (user.isStaff) return const SizedBox.shrink();
    return ValueListenableBuilder<List<String>>(
      valueListenable: Services.availability.banners,
      builder: (context, ids, _) {
        final l = context.l10n;
        return Column(
          children: [
            for (final id in ids)
              if (catalog.model(id) != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    key: Key('available-bar-$id'),
                    color: AppColors.tint,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Services.availability.dismiss(id);
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) =>
                              ModelDetailsScreen(user: user, modelId: id),
                        ));
                      },
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
                        child: Row(
                          children: [
                            const Icon(Icons.notifications_active_outlined,
                                color: AppColors.onTint),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                  l.favAvailableBanner(catalog.model(id)!.name),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                            ),
                            IconButton(
                              tooltip: l.close,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () =>
                                  Services.availability.dismiss(id),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}
