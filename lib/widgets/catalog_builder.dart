import 'package:flutter/material.dart';

import '../app/services.dart';
import '../models/catalog.dart';
import 'messages.dart';

/// Listens to the live catalog and builds [builder] once data is available.
/// Handles the loading, error and empty states in one place.
class CatalogBuilder extends StatelessWidget {
  const CatalogBuilder({
    super.key,
    required this.builder,
    required this.loading,
  });

  final Widget Function(BuildContext context, Catalog catalog) builder;

  /// Skeleton shown until the first snapshot arrives.
  final Widget loading;

  @override
  Widget build(BuildContext context) {
    final repo = Services.catalog;
    return StreamBuilder<Catalog>(
      stream: repo.watch(),
      initialData: repo.latest,
      builder: (context, snapshot) {
        final catalog = snapshot.data;
        if (catalog != null && !catalog.isEmpty) return builder(context, catalog);
        if (snapshot.hasError || repo.lastError != null) {
          return EmptyState(
            icon: Icons.cloud_off_outlined,
            message: friendlyError(snapshot.error ?? repo.lastError!),
            actionLabel: 'Try again',
            onAction: repo.retry,
          );
        }
        if (catalog == null) return loading;
        return const EmptyState(
          icon: Icons.inventory_2_outlined,
          message: 'The catalog is empty. Debug builds fill it with sample '
              'equipment on the first run.',
        );
      },
    );
  }
}
