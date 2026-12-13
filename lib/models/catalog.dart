import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/reservation_rules.dart';
import 'localized_text.dart';

/// Catalog data model: category -> many models -> many physical units.
/// Firestore collections: `categories`, `models`, `units`, `branches`.
/// Availability ("6 of 8 free") is always computed from the units.

enum UnitStatus { available, loaned, reserved, maintenance, inReview }

extension UnitStatusX on UnitStatus {
  String get key => name;

  String get label => switch (this) {
        UnitStatus.available => 'Available',
        UnitStatus.loaned => 'On loan',
        UnitStatus.reserved => 'Reserved',
        UnitStatus.maintenance => 'Maintenance',
        UnitStatus.inReview => 'In review',
      };

  static UnitStatus fromKey(Object? key) => UnitStatus.values.firstWhere(
        (s) => s.name == key,
        orElse: () => UnitStatus.maintenance,
      );
}

class EquipmentCategory {
  const EquipmentCategory({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorHex,
    this.tintHex,
    this.order = 0,
  });

  final String id;
  final LText name;
  final String iconKey;

  /// Icon and illustration colour.
  final String colorHex;

  /// Tile background; derived from [colorHex] when missing.
  final String? tintHex;
  final int order;

  factory EquipmentCategory.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    return EquipmentCategory(
      id: doc.id,
      name: LText.fromRaw(d['name']),
      iconKey: d['iconKey'] as String? ?? 'board',
      colorHex: d['colorHex'] as String? ?? '#246C67',
      tintHex: d['tintHex'] as String?,
      order: (d['order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name.toMap(),
        'iconKey': iconKey,
        'colorHex': colorHex,
        'tintHex': tintHex,
        'order': order,
      };
}

class ModelConfiguration {
  const ModelConfiguration({required this.name, required this.specs});

  final String name;
  final String specs;

  factory ModelConfiguration.fromMap(Map<String, dynamic> m) =>
      ModelConfiguration(
        name: m['name'] as String? ?? '',
        specs: m['specs'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {'name': name, 'specs': specs};
}

class EquipmentModel {
  const EquipmentModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.specs,
    this.tags = const [],
    this.os = '',
    this.configurations = const [],
    this.boxContents = const [],
    this.imageUrl,
    this.order = 0,
    this.dailyPrice,
    this.deviceValue,
  });

  final String id;
  final String categoryId;
  final String name;
  final String specs;
  final List<LText> tags;

  /// "win", "mac", "linux" or empty for non-computers.
  final String os;
  final List<ModelConfiguration> configurations;

  /// What the box should contain; used by the return check.
  final List<LText> boxContents;
  final String? imageUrl;
  final int order;

  /// F7: rent per day and device value in whole shekels (₪). Null until the
  /// prices are loaded into Firestore (scripts/set_prices.mjs).
  final int? dailyPrice;
  final int? deviceValue;

  bool get hasPrice => (dailyPrice ?? 0) > 0 && deviceValue != null;

  factory EquipmentModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    List<LText> texts(Object? v) =>
        (v as List?)?.map(LText.fromRaw).toList() ?? const [];
    return EquipmentModel(
      id: doc.id,
      categoryId: d['categoryId'] as String? ?? '',
      name: d['name'] as String? ?? doc.id,
      specs: d['specs'] as String? ?? '',
      tags: texts(d['tags']),
      os: d['os'] as String? ?? '',
      configurations: ((d['configurations'] as List?) ?? const [])
          .map((e) =>
              ModelConfiguration.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      boxContents: texts(d['boxContents']),
      imageUrl: d['imageUrl'] as String?,
      order: (d['order'] as num?)?.toInt() ?? 0,
      dailyPrice: (d['dailyPrice'] as num?)?.toInt(),
      deviceValue: (d['deviceValue'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toMap() => {
        'categoryId': categoryId,
        'name': name,
        'specs': specs,
        'tags': tags.map((t) => t.toMap()).toList(),
        'os': os,
        'configurations': configurations.map((c) => c.toMap()).toList(),
        'boxContents': boxContents.map((t) => t.toMap()).toList(),
        'imageUrl': imageUrl,
        'order': order,
        if (dailyPrice != null) 'dailyPrice': dailyPrice,
        if (deviceValue != null) 'deviceValue': deviceValue,
      };
}

List<Booking> parseBookings(Object? raw) => ((raw as List?) ?? const [])
    .map((e) => Booking.fromMap(Map<String, dynamic>.from(e as Map)))
    .toList();

class EquipmentUnit {
  const EquipmentUnit({
    required this.id,
    required this.modelId,
    required this.configName,
    required this.branchId,
    required this.status,
    required this.qrCode,
    this.bookings = const [],
    this.currentReservationId,
  });

  final String id;
  final String modelId;
  final String configName;
  final String branchId;
  final UnitStatus status;
  final String qrCode;

  /// F4-8: booked day ranges of this unit (only reservation id and dates,
  /// no personal data).
  final List<Booking> bookings;
  final String? currentReservationId;

  bool get isFree => status == UnitStatus.available;

  /// Units in maintenance or review are never offered for a booking.
  bool get isBookable =>
      status != UnitStatus.maintenance && status != UnitStatus.inReview;

  factory EquipmentUnit.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    return EquipmentUnit(
      id: doc.id,
      modelId: d['modelId'] as String? ?? '',
      configName: d['configName'] as String? ?? '',
      branchId: d['branchId'] as String? ?? '',
      status: UnitStatusX.fromKey(d['status']),
      qrCode: d['qrCode'] as String? ?? doc.id,
      bookings: parseBookings(d['bookings']),
      currentReservationId: d['currentReservationId'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'modelId': modelId,
        'configName': configName,
        'branchId': branchId,
        'status': status.key,
        'qrCode': qrCode,
      };
}

class Branch {
  const Branch({
    required this.id,
    required this.name,
    required this.hours,
    required this.location,
  });

  final String id;
  final LText name;
  final LText hours;
  final LText location;

  factory Branch.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    return Branch(
      id: doc.id,
      name: LText.fromRaw(d['name']),
      hours: LText.fromRaw(d['hours']),
      location: LText.fromRaw(d['location']),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name.toMap(),
        'hours': hours.toMap(),
        'location': location.toMap(),
      };
}

/// An immutable snapshot of the whole catalog with computed availability.
class Catalog {
  Catalog({
    required List<EquipmentCategory> categories,
    required List<EquipmentModel> models,
    required this.units,
    required this.branches,
  })  : categories = [...categories]
          ..sort((a, b) => a.order.compareTo(b.order)),
        models = [...models]..sort((a, b) {
            final byOrder = a.order.compareTo(b.order);
            return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
          }) {
    for (final m in this.models) {
      _modelsByCategory.putIfAbsent(m.categoryId, () => []).add(m);
    }
    for (final u in units) {
      _unitsByModel.putIfAbsent(u.modelId, () => []).add(u);
    }
  }

  final List<EquipmentCategory> categories;
  final List<EquipmentModel> models;
  final List<EquipmentUnit> units;
  final List<Branch> branches;

  final Map<String, List<EquipmentModel>> _modelsByCategory = {};
  final Map<String, List<EquipmentUnit>> _unitsByModel = {};

  bool get isEmpty => models.isEmpty;
  int get totalUnits => units.length;
  int get freeNow => units.where((u) => u.isFree).length;

  EquipmentCategory? category(String id) =>
      categories.where((c) => c.id == id).firstOrNull;
  EquipmentModel? model(String id) =>
      models.where((m) => m.id == id).firstOrNull;
  Branch? branch(String id) => branches.where((b) => b.id == id).firstOrNull;

  List<EquipmentModel> modelsOf(String categoryId) =>
      _modelsByCategory[categoryId] ?? const [];

  List<EquipmentUnit> unitsOf(String modelId) =>
      _unitsByModel[modelId] ?? const [];

  int total(String modelId, {String? configName, String? branchId}) =>
      _filter(modelId, configName, branchId).length;

  int free(String modelId, {String? configName, String? branchId}) =>
      _filter(modelId, configName, branchId).where((u) => u.isFree).length;

  Iterable<EquipmentUnit> _filter(
          String modelId, String? configName, String? branchId) =>
      unitsOf(modelId).where((u) =>
          (configName == null || u.configName == configName) &&
          (branchId == null || u.branchId == branchId));

  int categoryUnits(String categoryId) =>
      modelsOf(categoryId).fold(0, (n, m) => n + total(m.id));

  int categoryFree(String categoryId) =>
      modelsOf(categoryId).fold(0, (n, m) => n + free(m.id));
}
