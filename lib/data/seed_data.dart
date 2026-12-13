import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/enums.dart';
import '../models/item.dart';
import '../models/item_component.dart';
import 'translations.dart';

/// Demo inventory, written once when the `items` collection is empty,
/// so the app can be checked right after the first run.
const List<Item> demoItems = [
  Item(
    id: 'A-01',
    code: 'A-01',
    name: 'Basic Arduino kit',
    category: ItemCategory.kit,
    status: ItemStatus.available,
    shelf: 'Shelf B1',
    needsApproval: false,
    components: [
      ItemComponent(name: 'Arduino Uno board', quantity: 1),
      ItemComponent(name: 'Breadboard', quantity: 1),
      ItemComponent(name: 'USB cable', quantity: 1),
      ItemComponent(name: 'Jumper wires', quantity: 20),
    ],
  ),
  Item(
    id: 'A-03',
    code: 'A-03',
    name: 'Arduino kit with sensors',
    category: ItemCategory.kit,
    status: ItemStatus.available,
    shelf: 'Shelf B2',
    needsApproval: false,
    components: [
      ItemComponent(name: 'Arduino Uno board', quantity: 1),
      ItemComponent(name: 'Breadboard', quantity: 1),
      ItemComponent(name: 'Temperature sensor', quantity: 2),
      ItemComponent(name: 'Jumper wires', quantity: 20),
    ],
  ),
  Item(
    id: 'H-11',
    code: 'H-11',
    name: 'Sensor kit',
    category: ItemCategory.kit,
    status: ItemStatus.available,
    shelf: 'Shelf C1',
    needsApproval: false,
    components: [
      ItemComponent(name: 'Ultrasonic distance sensor', quantity: 1),
      ItemComponent(name: 'Motion sensor', quantity: 1),
      ItemComponent(name: 'Light sensor', quantity: 2),
      ItemComponent(name: 'Resistors', quantity: 10),
    ],
  ),
  Item(
    id: 'R-02',
    code: 'R-02',
    name: 'Raspberry Pi kit',
    category: ItemCategory.kit,
    status: ItemStatus.available,
    shelf: 'Shelf C2',
    needsApproval: false,
    components: [
      ItemComponent(name: 'Raspberry Pi 4 board', quantity: 1),
      ItemComponent(name: 'Power supply', quantity: 1),
      ItemComponent(name: 'Memory card', quantity: 1),
    ],
  ),
  Item(
    id: 'L-07',
    code: 'L-07',
    name: 'Dell Latitude laptop',
    category: ItemCategory.laptop,
    status: ItemStatus.available,
    shelf: 'Laptop cabinet 1',
    needsApproval: true,
    components: [
      ItemComponent(name: 'Laptop', quantity: 1),
      ItemComponent(name: 'Charger', quantity: 1),
    ],
  ),
  Item(
    id: 'W-01',
    code: 'W-01',
    name: 'Workstation with graphics card',
    category: ItemCategory.workstation,
    status: ItemStatus.available,
    shelf: 'Desk 4',
    needsApproval: true,
    components: [
      ItemComponent(name: 'Computer', quantity: 1),
      ItemComponent(name: 'Keyboard', quantity: 1),
      ItemComponent(name: 'Mouse', quantity: 1),
    ],
  ),
];

/// Adds Arabic and Hebrew display names; the English names stay the stable
/// component keys.
Item _withTranslations(Item i) => Item(
      id: i.id,
      code: i.code,
      name: i.name,
      category: i.category,
      status: i.status,
      shelf: i.shelf,
      needsApproval: i.needsApproval,
      nameI18n: tr(i.name),
      shelfI18n: tr(i.shelf),
      components: [
        for (final c in i.components)
          ItemComponent(
              name: c.name, quantity: c.quantity, nameI18n: tr(c.name)),
      ],
    );

Future<void> seedDemoItemsIfEmpty(FirebaseFirestore db) async {
  final items = db.collection('items');
  final existing = await items.limit(1).get();
  if (existing.docs.isNotEmpty) return;

  final batch = db.batch();
  for (final item in demoItems) {
    batch.set(items.doc(item.id), {
      ..._withTranslations(item).toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
  await batch.commit();
}
