import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/item.dart';

/// Catalog snapshot plus whether it came from the offline cache (NFR-16).
class CatalogData {
  const CatalogData({required this.items, required this.fromCache});

  final List<Item> items;
  final bool fromCache;
}

class ItemRepository {
  ItemRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _items =>
      _db.collection('items');

  /// FR-3: live catalog. Firestore pushes status changes within seconds (FR-4).
  Stream<CatalogData> watchCatalog() {
    return _items.snapshots(includeMetadataChanges: true).map((snapshot) {
      final items = snapshot.docs.map(Item.fromDoc).toList()
        ..sort((a, b) => a.code.compareTo(b.code));
      return CatalogData(items: items, fromCache: snapshot.metadata.isFromCache);
    });
  }

  /// FR-4: live item page.
  Stream<Item?> watchItem(String id) => _items
      .doc(id)
      .snapshots()
      .map((doc) => doc.exists ? Item.fromDoc(doc) : null);

  /// FR-5: resolves a scanned or typed code to an item.
  Future<Item?> findByCode(String code) async {
    final query = await _items.where('code', isEqualTo: code).limit(1).get();
    if (query.docs.isEmpty) return null;
    return Item.fromDoc(query.docs.first);
  }
}
