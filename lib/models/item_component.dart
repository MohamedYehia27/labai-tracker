/// One component inside a kit, with the quantity the kit should contain.
class ItemComponent {
  const ItemComponent({required this.name, required this.quantity});

  final String name;
  final int quantity;

  factory ItemComponent.fromMap(Map<String, dynamic> map) => ItemComponent(
        name: map['name'] as String? ?? '',
        quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      );

  Map<String, dynamic> toMap() => {'name': name, 'quantity': quantity};
}
