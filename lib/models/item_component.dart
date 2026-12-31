import 'localized_text.dart';

/// One component inside a kit, with the quantity the kit should contain.
class ItemComponent {
  const ItemComponent({
    required this.name,
    required this.quantity,
    this.nameI18n = const LText.empty(),
  });

  /// Stable key: damage reports and return checks match on this string.
  final String name;
  final int quantity;

  /// Optional translations of [name], for display only.
  final LText nameI18n;

  String labelFor(String lang) => nameI18n.isEmpty ? name : nameI18n.of(lang);

  factory ItemComponent.fromMap(Map<String, dynamic> map) => ItemComponent(
        name: map['name'] as String? ?? '',
        quantity: (map['quantity'] as num?)?.toInt() ?? 1,
        nameI18n: LText.fromRaw(map['nameI18n']),
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'quantity': quantity,
        if (!nameI18n.isEmpty) 'nameI18n': nameI18n.toMap(),
      };
}
