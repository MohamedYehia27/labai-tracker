import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/favorites_repository.dart';
import '../domain/favorites_rules.dart';
import '../models/favorite.dart';

enum FavoriteResult { added, removed, full }

/// F11: the signed-in student's favourites, live. Attached for students only,
/// so [enabled] is false for staff and admins (they never see the heart).
class FavoritesController extends ChangeNotifier {
  FavoritesController({FavoritesRepository? repository})
      : _repository = repository;

  FavoritesRepository? _repository;
  FavoritesRepository get _repo => _repository ??= FavoritesRepository();

  String? _uid;
  StreamSubscription<List<Favorite>>? _sub;
  Map<String, Favorite> _items = const {};
  bool _loaded = false;

  bool get enabled => _uid != null;

  /// True once the first list from Firestore arrived.
  bool get loaded => _loaded;

  List<Favorite> get items => _items.values.toList()
    ..sort((a, b) => (a.createdAt ?? DateTime(0))
        .compareTo(b.createdAt ?? DateTime(0)));
  int get count => _items.length;
  bool isFavorite(String modelId) => _items.containsKey(modelId);
  bool alertOn(String modelId) =>
      _items[modelId]?.notifyWhenAvailable ?? false;

  /// Model ids that wait to be told (F11-3).
  Set<String> get alerts => {
        for (final f in _items.values)
          if (f.notifyWhenAvailable) f.modelId,
      };

  void attach(String uid) {
    if (_uid == uid) return;
    detach();
    _uid = uid;
    _sub = _repo.watch(uid).listen((list) {
      _items = {for (final f in list) f.modelId: f};
      _loaded = true;
      notifyListeners();
    }, onError: (_) {});
    notifyListeners();
  }

  void detach() {
    _sub?.cancel();
    _sub = null;
    _uid = null;
    _items = const {};
    _loaded = false;
    notifyListeners();
  }

  /// The heart: adds or removes. A model that is not available when it is
  /// added gets its alert switched on at once (F11-3).
  Future<FavoriteResult> toggle(String modelId,
      {required bool available}) async {
    final uid = _uid;
    if (uid == null) return FavoriteResult.removed;
    if (isFavorite(modelId)) {
      _items = Map.of(_items)..remove(modelId);
      notifyListeners();
      await _repo.remove(uid, modelId);
      return FavoriteResult.removed;
    }
    if (!FavoritesRules.canAddAnother(count)) return FavoriteResult.full;
    _items = {..._items, modelId: Favorite(modelId: modelId, notifyWhenAvailable: !available)};
    notifyListeners();
    await _repo.add(uid, modelId, notify: !available);
    return FavoriteResult.added;
  }

  /// The "notify me when available" switch. Turning it on for a model that
  /// is not a favourite yet makes it one.
  Future<FavoriteResult> setNotify(String modelId, bool on) async {
    final uid = _uid;
    if (uid == null) return FavoriteResult.removed;
    if (!isFavorite(modelId)) {
      if (!on) return FavoriteResult.removed;
      if (!FavoritesRules.canAddAnother(count)) return FavoriteResult.full;
      _items = {..._items, modelId: Favorite(modelId: modelId, notifyWhenAvailable: true)};
      notifyListeners();
      await _repo.add(uid, modelId, notify: true);
      return FavoriteResult.added;
    }
    _items = {
      ..._items,
      modelId: Favorite(
          modelId: modelId,
          notifyWhenAvailable: on,
          createdAt: _items[modelId]!.createdAt)
    };
    notifyListeners();
    await _repo.setNotify(uid, modelId, on);
    return FavoriteResult.added;
  }

  /// F11-5: the notice was sent; the alert goes off.
  Future<void> markNotified(String modelId) async {
    final uid = _uid;
    if (uid == null) return;
    await _repo.markNotified(uid, modelId);
  }
}
