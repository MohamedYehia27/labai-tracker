import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/catalog_repository.dart';
import '../domain/favorites_rules.dart';
import '../models/catalog.dart';
import 'favorites_controller.dart';

/// F11: watches the live catalog for the models the student wants to hear
/// about. It adds no reads of its own: the catalog listener already exists
/// and is shared, and only models with an alert switched on are looked at
/// (Spark plan). When a model goes from no free unit to one or more:
///  - the alert is switched off and `notifiedAt` is set (once per
///    availability, F11-5),
///  - a local notification is shown (F11-4), unless this is the first look
///    after the app was opened, which means the device became free while the
///    app was closed: then only the Home bar tells (F11-6).
class AvailabilityWatcher {
  AvailabilityWatcher({
    required this.favorites,
    required this.catalog,
    required this.notify,
  });

  final FavoritesController favorites;
  final CatalogSource catalog;

  /// Shows the local notification for a model (id, name).
  final Future<void> Function(String modelId, String modelName) notify;

  /// F11-6: models that are available now and wait to be shown on Home.
  final ValueNotifier<List<String>> banners = ValueNotifier(const []);

  StreamSubscription<Catalog>? _sub;
  final Map<String, int> _previousFree = {};
  final Set<String> _firing = {};
  bool _firstLook = true;
  bool _running = false;

  void start() {
    if (_running) return;
    _running = true;
    _firstLook = true;
    favorites.addListener(evaluate);
    _sub = catalog.watch().listen((_) => evaluate(), onError: (_) {});
    evaluate();
  }

  void stop() {
    _running = false;
    favorites.removeListener(evaluate);
    _sub?.cancel();
    _sub = null;
    _previousFree.clear();
    _firing.clear();
    banners.value = const [];
  }

  void dismiss(String modelId) =>
      banners.value = [for (final m in banners.value) if (m != modelId) m];

  /// Looks at the catalog once. Also called when the favourites change.
  Future<void> evaluate() async {
    final data = catalog.latest;
    if (!_running || data == null || data.isEmpty || !favorites.loaded) return;
    final alerts = favorites.alerts;
    // Forget models whose alert is off, so the next alert starts fresh.
    _previousFree.removeWhere((id, _) => !alerts.contains(id));
    final current = {for (final id in alerts) id: data.free(id)};
    final fire = FavoritesRules.newlyAvailable(
      previousFree: _previousFree,
      currentFree: current,
      alerts: alerts.difference(_firing),
    );
    _previousFree
      ..clear()
      ..addAll(current);
    final live = !_firstLook;
    _firstLook = false;
    for (final id in fire) {
      _firing.add(id);
      try {
        await favorites.markNotified(id);
        banners.value = [...banners.value.where((m) => m != id), id];
        if (live) {
          final name = data.model(id)?.name ?? id;
          await notify(id, name);
        }
      } catch (_) {
        // Offline or refused: try again at the next look.
      } finally {
        _firing.remove(id);
      }
    }
  }
}
