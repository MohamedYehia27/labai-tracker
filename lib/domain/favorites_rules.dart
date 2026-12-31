/// F11 rules. Pure Dart, no Firebase.
class FavoritesRules {
  FavoritesRules._();

  /// F11-8: favourites per student.
  static const int maxFavorites = 20;

  static bool canAddAnother(int currentCount) => currentCount < maxFavorites;

  /// F11-4, F11-5: the models whose alert must fire now. A model fires when
  /// it has an alert and its free units went from none to at least one.
  /// [previousFree] is what was seen last time; a model not seen yet counts
  /// as "none" (the alert was set because it was unavailable). A model that
  /// stays available does not fire again: after a notice the alert is
  /// switched off, so it is no longer in [alerts].
  static List<String> newlyAvailable({
    required Map<String, int> previousFree,
    required Map<String, int> currentFree,
    required Set<String> alerts,
  }) =>
      [
        for (final id in alerts)
          if ((previousFree[id] ?? 0) == 0 && (currentFree[id] ?? 0) >= 1) id,
      ];
}
