import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/enums.dart';
import '../models/item.dart';
import '../models/item_component.dart';

/// Demo inventory, written once when the `items` collection is empty,
/// so the app can be checked right after the first run.
const List<Item> demoItems = [
  Item(
    id: 'A-01',
    code: 'A-01',
    name: 'ערכת ארדואינו בסיסית',
    category: ItemCategory.kit,
    status: ItemStatus.available,
    shelf: 'מדף B1',
    needsApproval: false,
    components: [
      ItemComponent(name: 'לוח ארדואינו Uno', quantity: 1),
      ItemComponent(name: 'מטריצת חיבורים', quantity: 1),
      ItemComponent(name: 'כבל USB', quantity: 1),
      ItemComponent(name: 'כבלי חיבור', quantity: 20),
    ],
  ),
  Item(
    id: 'A-03',
    code: 'A-03',
    name: 'ערכת ארדואינו עם חיישנים',
    category: ItemCategory.kit,
    status: ItemStatus.available,
    shelf: 'מדף B2',
    needsApproval: false,
    components: [
      ItemComponent(name: 'לוח ארדואינו Uno', quantity: 1),
      ItemComponent(name: 'מטריצת חיבורים', quantity: 1),
      ItemComponent(name: 'חיישן טמפרטורה', quantity: 2),
      ItemComponent(name: 'כבלי חיבור', quantity: 20),
    ],
  ),
  Item(
    id: 'H-11',
    code: 'H-11',
    name: 'ערכת חיישנים',
    category: ItemCategory.kit,
    status: ItemStatus.available,
    shelf: 'מדף C1',
    needsApproval: false,
    components: [
      ItemComponent(name: 'חיישן מרחק אולטרסוני', quantity: 1),
      ItemComponent(name: 'חיישן תנועה', quantity: 1),
      ItemComponent(name: 'חיישן אור', quantity: 2),
      ItemComponent(name: 'נגדים', quantity: 10),
    ],
  ),
  Item(
    id: 'R-02',
    code: 'R-02',
    name: 'ערכת רספברי פיי',
    category: ItemCategory.kit,
    status: ItemStatus.available,
    shelf: 'מדף C2',
    needsApproval: false,
    components: [
      ItemComponent(name: 'לוח רספברי פיי 4', quantity: 1),
      ItemComponent(name: 'ספק כוח', quantity: 1),
      ItemComponent(name: 'כרטיס זיכרון', quantity: 1),
    ],
  ),
  Item(
    id: 'L-07',
    code: 'L-07',
    name: 'מחשב נייד Dell Latitude',
    category: ItemCategory.laptop,
    status: ItemStatus.available,
    shelf: 'ארון מחשבים 1',
    needsApproval: true,
    components: [
      ItemComponent(name: 'מחשב נייד', quantity: 1),
      ItemComponent(name: 'מטען', quantity: 1),
    ],
  ),
  Item(
    id: 'W-01',
    code: 'W-01',
    name: 'תחנת עבודה עם כרטיס גרפי',
    category: ItemCategory.workstation,
    status: ItemStatus.available,
    shelf: 'עמדה 4',
    needsApproval: true,
    components: [
      ItemComponent(name: 'מחשב', quantity: 1),
      ItemComponent(name: 'מקלדת', quantity: 1),
      ItemComponent(name: 'עכבר', quantity: 1),
    ],
  ),
];

Future<void> seedDemoItemsIfEmpty(FirebaseFirestore db) async {
  final items = db.collection('items');
  final existing = await items.limit(1).get();
  if (existing.docs.isNotEmpty) return;

  final batch = db.batch();
  for (final item in demoItems) {
    batch.set(items.doc(item.id), {
      ...item.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
  await batch.commit();
}
