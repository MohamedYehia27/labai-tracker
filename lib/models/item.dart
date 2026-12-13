import 'package:cloud_firestore/cloud_firestore.dart';

import 'enums.dart';
import 'item_component.dart';

/// A lab item: a kit, a laptop or a workstation. Firestore collection `items`.
class Item {
  const Item({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
    required this.status,
    required this.shelf,
    required this.needsApproval,
    required this.components,
    this.currentLoanId,
  });

  final String id;

  /// Short code printed on the item and encoded in its QR, e.g. "A-03".
  final String code;
  final String name;
  final ItemCategory category;
  final ItemStatus status;
  final String shelf;

  /// Laptops and workstations need staff approval (FR-7, next sprint).
  final bool needsApproval;
  final List<ItemComponent> components;
  final String? currentLoanId;

  factory Item.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawComponents = (data['components'] as List?) ?? const [];
    return Item(
      id: doc.id,
      code: data['code'] as String? ?? doc.id,
      name: data['name'] as String? ?? '',
      category: ItemCategoryX.fromKey(data['category']),
      status: ItemStatusX.fromKey(data['status']),
      shelf: data['shelf'] as String? ?? '',
      needsApproval: data['needsApproval'] as bool? ?? false,
      components: rawComponents
          .map((e) => ItemComponent.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      currentLoanId: data['currentLoanId'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'code': code,
        'name': name,
        'category': category.key,
        'status': status.key,
        'shelf': shelf,
        'needsApproval': needsApproval,
        'components': components.map((c) => c.toMap()).toList(),
        'currentLoanId': currentLoanId,
      };
}
