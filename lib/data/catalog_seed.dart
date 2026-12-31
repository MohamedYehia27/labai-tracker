/// Sample catalog: categories, models, units and branches.
///
/// The app never writes these collections (see firestore.rules). The data is
/// exported to `scripts/seed_catalog_data.json` and written by
/// `scripts/seed_catalog.mjs` with admin credentials. To regenerate the JSON
/// after editing this file, run:
///   flutter test test/tool/export_seed_test.dart
///
/// Units whose id is a legacy item code (A-01, A-03, H-11, R-02, L-07, W-01)
/// are the same physical items as the demo documents in `items`, so scanning
/// those codes keeps working and keeps the unit status in sync.
library;

import '../models/catalog.dart';
import '../models/localized_text.dart';
import 'translations.dart';

/// One document of the seed: collection, fixed document id and its fields.
typedef SeedDoc = ({String collection, String id, Map<String, dynamic> data});

List<SeedDoc> buildCatalogSeed() {
  final docs = <SeedDoc>[];
  void put(String col, String id, Map<String, dynamic> data) =>
      docs.add((collection: col, id: id, data: data));

  for (final c in _categories) {
    put('categories', c.id, c.toMap());
  }
  for (final b in _branches) {
    put('branches', b.id, b.toMap());
  }

  var modelIndex = 0;
  var order = 0;
  for (final s in _specs) {
    final model = EquipmentModel(
      id: s.id,
      categoryId: s.category,
      name: s.name,
      specs: s.specs,
      tags: s.tags.map(tr).toList(),
      os: s.os,
      configurations: s.configs,
      boxContents:
          (s.box.isEmpty ? _defaultBox(s.category) : s.box).map(tr).toList(),
      order: order++,
      dailyPrice: _price(s).$1,
      deviceValue: _price(s).$2,
    );
    put('models', s.id, model.toMap());
    final legacy = _legacyUnits[s.id] ?? const <String>[];
    for (var i = 0; i < s.units; i++) {
      final id = i < legacy.length
          ? legacy[i]
          : '${s.id}-${(i + 1).toString().padLeft(2, '0')}';
      final isLegacy = i < legacy.length;
      final k = (i * 3 + modelIndex) % 13;
      final status = isLegacy
          ? UnitStatus.available
          : switch (k) {
              0 || 6 => UnitStatus.loaned,
              3 => UnitStatus.reserved,
              9 => UnitStatus.maintenance,
              _ => UnitStatus.available,
            };
      final unit = EquipmentUnit(
        id: id,
        modelId: s.id,
        configName: s.configs.isEmpty ? '' : s.configs[i % s.configs.length].name,
        branchId: _branches[(i + modelIndex) % _branches.length].id,
        status: status,
        qrCode: 'LABAI:$id',
      );
      put('units', id, unit.toMap());
    }
    modelIndex++;
  }

  return docs;
}

/// Prices (F7): (daily price ₪, device value ₪). Every model has one. These
/// are the values in the real Firestore (checked on 2026-12-31); a model
/// that is not listed gets its category default, so a new model is never
/// without a price (test/catalog_prices_test.dart fails otherwise).
(int, int) _price(_Spec s) {
  const prices = <String, (int, int)>{
    'adapter-12v': (1, 40),
    'arduino-mega': (4, 150),
    'arduino-uno-kit': (5, 250),
    'bench-supply': (10, 800),
    'bmp280': (1, 30),
    'breadboard': (1, 25),
    'dell-precision': (30, 9000),
    'dell-xps-15': (25, 8000),
    'dht22': (1, 30),
    'ds18b20': (1, 30),
    'elitebook-840': (18, 5000),
    'esp32-iot-kit': (5, 250),
    'ethernet': (1, 20),
    'function-generator': (15, 1500),
    'hall-effect': (1, 30),
    'hc-sr04': (1, 30),
    'hdmi': (1, 30),
    'hp-z2': (35, 10000),
    'imac-24': (28, 7000),
    'ir-obstacle': (1, 30),
    'jetson-nano': (12, 900),
    'jumper-fm': (1, 15),
    'jumper-mm': (1, 15),
    'latitude-5440': (15, 4500),
    'ldr': (1, 30),
    'legion-5': (25, 6500),
    'logic-analyzer': (8, 600),
    'macbook-air-m3': (22, 6000),
    'macbook-pro-14': (35, 10000),
    'microbit': (3, 120),
    'mpu6050': (1, 30),
    'mq2': (1, 30),
    'multimeter': (4, 250),
    'oscilloscope': (25, 3000),
    'pir': (1, 30),
    'raspberry-pi-5': (8, 500),
    'rog-g14': (30, 7500),
    'rtx-4090-workstation': (80, 20000),
    'sensor-pack-37': (5, 200),
    'soil-moisture': (1, 30),
    'sound-sensor': (1, 30),
    'stm32-nucleo': (4, 150),
    'surface-laptop-5': (20, 5500),
    'thinkpad-x1': (25, 7500),
    'ttp223': (1, 30),
    'usb-a-b': (1, 15),
    'usb-c': (1, 25),
  };
  final o = prices[s.id];
  if (o != null) return o;
  return switch (s.category) {
    'laptops' => (22, 6500),
    'workstations' => (30, 9000),
    'boards' => (5, 250),
    'sensors' => (1, 30),
    'measurement' => (10, 800),
    _ => (1, 30),
  };
}

List<String> _defaultBox(String category) => switch (category) {
      'laptops' => const ['Laptop', 'Charger', 'USB-C cable', 'Carry sleeve'],
      'workstations' => const ['Computer', 'Keyboard', 'Mouse', 'Power cable'],
      'boards' => const ['Board', 'USB cable', 'Quick-start card'],
      'sensors' => const ['Sensor module', 'Dupont cables', 'Quick-start card'],
      'measurement' => const ['Instrument', 'Probes', 'Power cable'],
      _ => const ['Item'],
    };

const _legacyUnits = <String, List<String>>{
  'arduino-uno-kit': ['A-01', 'A-03'],
  'sensor-pack-37': ['H-11'],
  'raspberry-pi-5': ['R-02'],
  'latitude-5440': ['L-07'],
  'rtx-4090-workstation': ['W-01'],
};

LText _l(String en, String ar, String he) => LText({'en': en, 'ar': ar, 'he': he});

final _branches = <Branch>[
  Branch(
    id: 'eng-lab',
    name: _l('Engineering lab · Bldg 3', 'مختبر الهندسة · مبنى 3', 'מעבדת הנדסה · בניין 3'),
    hours: _l('Open until 18:00', 'مفتوح حتى 18:00', 'פתוח עד 18:00'),
    location: _l('Building 3, ground floor', 'المبنى 3، الطابق الأرضي', 'בניין 3, קומת קרקע'),
  ),
  Branch(
    id: 'library',
    name: _l('Library counter', 'كاونتر المكتبة', 'דלפק הספרייה'),
    hours: _l('Open until 20:00', 'مفتوح حتى 20:00', 'פתוח עד 20:00'),
    location: _l('Main library, entrance hall', 'المكتبة الرئيسية، قاعة المدخل', 'הספרייה המרכזית, אולם הכניסה'),
  ),
  Branch(
    id: 'cs-112',
    name: _l('CS building · Room 112', 'مبنى الحاسوب · غرفة 112', 'בניין מחשבים · חדר 112'),
    hours: _l('Open until 16:00', 'مفتوح حتى 16:00', 'פתוח עד 16:00'),
    location: _l('CS building, first floor', 'مبنى الحاسوب، الطابق الأول', 'בניין מחשבים, קומה ראשונה'),
  ),
];

final _categories = <EquipmentCategory>[
  EquipmentCategory(
      id: 'laptops', name: _l('Laptops', 'حواسيب محمولة', 'מחשבים ניידים'),
      iconKey: 'laptop', colorHex: '#246C67', tintHex: '#E3F0EE', order: 0),
  EquipmentCategory(
      id: 'workstations', name: _l('Workstations', 'محطات عمل', 'תחנות עבודה'),
      iconKey: 'desktop', colorHex: '#3A6E80', tintHex: '#E4EFF2', order: 1),
  EquipmentCategory(
      id: 'boards', name: _l('Dev boards', 'لوحات تطوير', 'לוחות פיתוח'),
      iconKey: 'board', colorHex: '#4B6F2E', tintHex: '#EAF2E2', order: 2),
  EquipmentCategory(
      id: 'sensors', name: _l('Sensors', 'حساسات', 'חיישנים'),
      iconKey: 'sensor', colorHex: '#A4573A', tintHex: '#F7EAE3', order: 3),
  EquipmentCategory(
      id: 'measurement', name: _l('Measurement', 'أجهزة قياس', 'מכשירי מדידה'),
      iconKey: 'meter', colorHex: '#935049', tintHex: '#F4E9E8', order: 4),
  EquipmentCategory(
      id: 'cables', name: _l('Cables & power', 'كابلات وطاقة', 'כבלים וחשמל'),
      iconKey: 'cable', colorHex: '#7A6125', tintHex: '#F6EEDB', order: 5),
];

class _Spec {
  const _Spec(
    this.id,
    this.category,
    this.name,
    this.specs,
    this.units, {
    this.tags = const [],
    this.os = '',
    this.configs = const [],
    this.box = const [],
  });

  final String id;
  final String category;
  final String name;
  final String specs;
  final int units;
  final List<String> tags;
  final String os;
  final List<ModelConfiguration> configs;
  final List<String> box;
}

const _specs = <_Spec>[
  // Laptops (9 models, 42 units)
  _Spec('dell-xps-15', 'laptops', 'Dell XPS 15', 'i7 · 32 GB · RTX 4050', 6,
      tags: ['AI / GPU'],
      os: 'win',
      configs: [
        ModelConfiguration(name: 'Standard', specs: 'i7 · 32 GB · RTX 4050 · 1 TB'),
        ModelConfiguration(name: 'Creator', specs: 'i9 · 64 GB · RTX 4060 · 2 TB'),
      ],
      box: ['Laptop', 'Charger 130 W', 'USB-C dock', 'Carry sleeve']),
  _Spec('macbook-air-m3', 'laptops', 'MacBook Air M3', 'M3 · 16 GB · 512 GB', 5,
      tags: ['Lightweight'],
      os: 'mac',
      configs: [
        ModelConfiguration(name: '16 GB', specs: 'M3 · 16 GB · 512 GB'),
        ModelConfiguration(name: '24 GB', specs: 'M3 · 24 GB · 1 TB'),
      ],
      box: ['Laptop', 'MagSafe charger', 'USB-C cable', 'Carry sleeve']),
  _Spec('macbook-pro-14', 'laptops', 'MacBook Pro 14 M3 Pro', 'M3 Pro · 18 GB · 512 GB', 4,
      tags: ['iOS dev'], os: 'mac'),
  _Spec('thinkpad-x1', 'laptops', 'ThinkPad X1 Carbon', 'i7 · 16 GB · Ubuntu', 5,
      tags: ['Linux-ready'], os: 'linux'),
  _Spec('legion-5', 'laptops', 'Lenovo Legion 5', 'Ryzen 7 · 16 GB · RTX 4060', 4,
      tags: ['AI / GPU'], os: 'win'),
  _Spec('rog-g14', 'laptops', 'ASUS ROG Zephyrus G14', 'Ryzen 9 · 32 GB · RTX 4070', 3,
      tags: ['AI / GPU'], os: 'win'),
  _Spec('elitebook-840', 'laptops', 'HP EliteBook 840', 'i5 · 16 GB · 512 GB', 6,
      tags: ['Office'], os: 'win'),
  _Spec('latitude-5440', 'laptops', 'Dell Latitude 5440', 'i5 · 16 GB · 512 GB', 5,
      tags: ['Office'], os: 'win'),
  _Spec('surface-laptop-5', 'laptops', 'Surface Laptop 5', 'i7 · 16 GB · 512 GB', 4,
      tags: ['Lightweight'], os: 'win'),

  // Workstations (4)
  _Spec('rtx-4090-workstation', 'workstations', 'RTX 4090 Workstation',
      'Ryzen 9 · 64 GB · RTX 4090', 3,
      tags: ['AI / GPU'], os: 'win'),
  _Spec('imac-24', 'workstations', 'iMac 24"', 'M3 · 16 GB · 4.5K display', 3,
      tags: ['iOS dev'], os: 'mac'),
  _Spec('dell-precision', 'workstations', 'Dell Precision 3680', 'Xeon · 64 GB · RTX A2000', 3,
      tags: ['Linux-ready'], os: 'linux'),
  _Spec('hp-z2', 'workstations', 'HP Z2 Tower G9', 'i9 · 32 GB · RTX 4070', 3,
      tags: ['Office'], os: 'win'),

  // Dev boards (7)
  _Spec('arduino-uno-kit', 'boards', 'Arduino Uno starter kit', '12 components', 6,
      tags: ['Beginner'],
      box: [
        'Arduino Uno R3',
        'USB cable',
        'Breadboard',
        'Jumper wires ×20',
        'LEDs ×5',
        'Resistors ×10',
        'Push buttons ×2',
        'Potentiometer',
        'Buzzer',
        'Temperature sensor ×2',
        '9V battery clip',
        'LCD 16×2',
      ]),
  _Spec('raspberry-pi-5', 'boards', 'Raspberry Pi 5 8 GB', '8 GB · Wi-Fi 5 · PCIe', 6,
      tags: ['Linux-ready'],
      box: ['Raspberry Pi 5', 'Power supply 27 W', 'microSD card', 'Case', 'HDMI cable']),
  _Spec('esp32-iot-kit', 'boards', 'ESP32 IoT kit', 'Wi-Fi · Bluetooth · 8 modules', 5,
      tags: ['IoT']),
  _Spec('stm32-nucleo', 'boards', 'STM32 Nucleo-64', 'Cortex-M4 · 180 MHz', 4,
      tags: ['Embedded']),
  _Spec('jetson-nano', 'boards', 'NVIDIA Jetson Nano', '4 GB · 128 CUDA cores', 3,
      tags: ['AI / GPU']),
  _Spec('arduino-mega', 'boards', 'Arduino Mega 2560', '54 I/O pins', 4,
      tags: ['Beginner']),
  _Spec('microbit', 'boards', 'micro:bit v2', 'Accelerometer · Bluetooth', 6,
      tags: ['Beginner']),

  // Sensors (14 types)
  _Spec('sensor-pack-37', 'sensors', '37-in-1 sensor pack', '37 modules', 4,
      tags: ['Beginner'],
      box: ['37 sensor modules', 'Storage box', 'Dupont cables', 'Quick-start card']),
  _Spec('hc-sr04', 'sensors', 'HC-SR04 ultrasonic', 'Distance 2–400 cm', 8),
  _Spec('dht22', 'sensors', 'DHT22', 'Temperature and humidity', 8),
  _Spec('pir', 'sensors', 'PIR motion sensor', 'HC-SR501 · 7 m range', 6),
  _Spec('mpu6050', 'sensors', 'MPU6050', '6-axis accelerometer and gyro', 6),
  _Spec('bmp280', 'sensors', 'BMP280', 'Pressure and altitude', 5),
  _Spec('mq2', 'sensors', 'MQ-2 gas sensor', 'Smoke and LPG', 4),
  _Spec('ldr', 'sensors', 'LDR light sensor', 'Analog light level', 6),
  _Spec('soil-moisture', 'sensors', 'Soil moisture sensor', 'Capacitive', 5),
  _Spec('ds18b20', 'sensors', 'DS18B20 probe', 'Waterproof temperature', 6),
  _Spec('ir-obstacle', 'sensors', 'IR obstacle sensor', '2–30 cm', 5),
  _Spec('sound-sensor', 'sensors', 'Sound sensor', 'Microphone module', 4),
  _Spec('hall-effect', 'sensors', 'Hall effect sensor', 'Magnetic field', 4),
  _Spec('ttp223', 'sensors', 'TTP223 touch sensor', 'Capacitive touch', 5),

  // Measurement (5)
  _Spec('oscilloscope', 'measurement', 'Digital oscilloscope', '100 MHz · 4 channels', 4,
      box: ['Oscilloscope', 'Probes ×4', 'Power cable', 'USB cable']),
  _Spec('multimeter', 'measurement', 'Digital multimeter', 'True RMS · auto range', 10,
      box: ['Multimeter', 'Test leads', 'Crocodile clips']),
  _Spec('logic-analyzer', 'measurement', 'Logic analyzer', '8 channels · 24 MHz', 4),
  _Spec('bench-supply', 'measurement', 'Bench power supply', '0–30 V · 0–5 A', 6),
  _Spec('function-generator', 'measurement', 'Function generator', '1 µHz–25 MHz', 3),

  // Cables & power (8)
  _Spec('usb-a-b', 'cables', 'USB-A to USB-B cable', '1.5 m', 8),
  _Spec('usb-c', 'cables', 'USB-C cable', '1 m · 100 W', 8),
  _Spec('jumper-mm', 'cables', 'Jumper wires M–M', '40 pcs', 8),
  _Spec('jumper-fm', 'cables', 'Jumper wires F–M', '40 pcs', 8),
  _Spec('breadboard', 'cables', 'Breadboard 830', '830 tie points', 8),
  _Spec('adapter-12v', 'cables', '12 V power adapter', '2 A · barrel jack', 8),
  _Spec('ethernet', 'cables', 'Ethernet cable', 'Cat 6 · 2 m', 8),
  _Spec('hdmi', 'cables', 'HDMI cable', '1.8 m · 4K', 8),
];
