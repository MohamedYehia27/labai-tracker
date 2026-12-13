import 'package:cloud_firestore/cloud_firestore.dart';

import 'enums.dart';
import 'item_component.dart';
import 'localized_text.dart';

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
    this.nameI18n = const LText.empty(),
    this.shelfI18n = const LText.empty(),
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

  /// Optional translations of [name] and [shelf], for display only.
  final LText nameI18n;
  final LText shelfI18n;

  String titleFor(String lang) => nameI18n.isEmpty ? name : nameI18n.of(lang);
  String shelfFor(String lang) =>
      shelfI18n.isEmpty ? shelf : shelfI18n.of(lang);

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
      nameI18n: LText.fromRaw(data['nameI18n']),
      shelfI18n: LText.fromRaw(data['shelfI18n']),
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
        if (!nameI18n.isEmpty) 'nameI18n': nameI18n.toMap(),
        if (!shelfI18n.isEmpty) 'shelfI18n': shelfI18n.toMap(),
      };
}
