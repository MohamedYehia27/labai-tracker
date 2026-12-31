import '../models/catalog.dart';
import 'reservation_rules.dart';

/// One device in the basket: a model and, when the model has several
/// configurations, the one the student chose on its page.
class CartItem {
  const CartItem({required this.modelId, this.configName});

  final String modelId;
  final String? configName;

  Map<String, dynamic> toJson() =>
      {'modelId': modelId, if (configName != null) 'config': configName};

  static CartItem? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['modelId'];
    if (id is! String || id.isEmpty) return null;
    final config = raw['config'];
    return CartItem(modelId: id, configName: config is String ? config : null);
  }
}

/// The candidate units of one basket line.
class CartLine {
  const CartLine({required this.item, required this.candidates});

  final CartItem item;
  final List<EquipmentUnit> candidates;
}

/// Basket rules. Pure Dart, no Firebase.
class CartRules {
  CartRules._();

  /// A basket holds at most this many devices (F10).
  static const int maxItems = ReservationRules.maxOpen;

  /// Units of [model] the student may be given for [item]: bookable and,
  /// when a configuration was chosen, of that configuration.
  static List<EquipmentUnit> candidatesFor(
          Catalog catalog, EquipmentModel model, CartItem item) =>
      catalog
          .unitsOf(model.id)
          .where((u) =>
              u.isBookable &&
              (item.configName == null ||
                  model.configurations.isEmpty ||
                  u.configName == item.configName))
          .toList();

  /// Gives every line its own free unit for [range], or null when no unit is
  /// left. One device can never serve two lines. Lines with the fewest
  /// candidates choose first, so a general line does not take the only unit
  /// of a specific one. The result is in the order of [lines].
  static List<String?> allocate({
    required List<CartLine> lines,
    required DateRange range,
    required DateTime now,
  }) {
    final result = List<String?>.filled(lines.length, null);
    final taken = <String>{};
    final order = List<int>.generate(lines.length, (i) => i)
      ..sort((a, b) {
        final c =
            lines[a].candidates.length.compareTo(lines[b].candidates.length);
        return c != 0 ? c : a.compareTo(b);
      });
    for (final i in order) {
      // Units that are free right now first, so a booking for today lands on
      // a unit that can really be handed over.
      final units = [...lines[i].candidates]..sort((a, b) {
          int rank(EquipmentUnit u) => u.status == UnitStatus.available ? 0 : 1;
          final r = rank(a).compareTo(rank(b));
          return r != 0 ? r : a.id.compareTo(b.id);
        });
      for (final u in units) {
        if (taken.contains(u.id)) continue;
        if (ReservationRules.isUnitFree(
            bookings: u.bookings, range: range, now: now)) {
          result[i] = u.id;
          taken.add(u.id);
          break;
        }
      }
    }
    return result;
  }

  /// The student may confirm only when nothing is red and the total of open
  /// bookings and basket devices stays within [maxItems].
  static bool fitsOpenLimit({required int openCount, required int items}) =>
      items >= 1 && openCount + items <= maxItems;
}
