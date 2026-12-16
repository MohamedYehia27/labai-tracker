import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../app/services.dart';
import '../models/catalog.dart';
import '../models/item_component.dart';

/// Where the catalog comes from. The app uses [CatalogRepository]; widget
/// tests plug in a fixed catalog.
abstract interface class CatalogSource {
  Catalog? get latest;
  Object? get lastError;
  Stream<Catalog> watch();
  Future<void> retry();

  /// Stops listening and forgets the catalog; [watch] starts again. Firestore
  /// ends the listeners for good when the user signs out.
  Future<void> reset();
}

/// Live catalog: listens to categories, models, units and branches once and
/// publishes a combined [Catalog] every time any of them changes.
class CatalogRepository implements CatalogSource {
  CatalogRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  final StreamController<Catalog> _controller = StreamController.broadcast();
  final List<StreamSubscription<dynamic>> _subs = [];
  bool _started = false;

  List<EquipmentCategory>? _categories;
  List<EquipmentModel>? _models;
  List<EquipmentUnit>? _units;
  List<Branch>? _branches;

  Catalog? _latest;
  Object? _lastError;

  /// The most recent catalog, so a new listener can paint immediately.
  @override
  Catalog? get latest => _latest;

  /// The last stream error, if the listeners failed (e.g. permission denied).
  @override
  Object? get lastError => _lastError;

  @override
  Stream<Catalog> watch() {
    _start();
    return _controller.stream;
  }

  void _start() {
    if (_started) return;
    _started = true;
    _listen<EquipmentCategory>('categories', EquipmentCategory.fromDoc,
        (v) => _categories = v);
    _listen<EquipmentModel>('models', EquipmentModel.fromDoc, (v) => _models = v);
    _listen<EquipmentUnit>('units', EquipmentUnit.fromDoc, (v) => _units = v);
    _listen<Branch>('branches', Branch.fromDoc, (v) => _branches = v);
  }

  void _listen<T>(
    String collection,
    T Function(DocumentSnapshot<Map<String, dynamic>>) parse,
    void Function(List<T>) assign,
  ) {
    _subs.add(_db.collection(collection).snapshots().listen(
      (snapshot) {
        assign(snapshot.docs.map(parse).toList());
        _lastError = null;
        _emit();
      },
      onError: (Object e, StackTrace s) {
        _lastError = e;
        _controller.addError(e, s);
      },
    ));
  }

  void _emit() {
    final c = _categories, m = _models, u = _units, b = _branches;
    if (c == null || m == null || u == null || b == null) return;
    _latest = Catalog(categories: c, models: m, units: u, branches: b);
    _controller.add(_latest!);
  }

  /// Restarts the listeners, e.g. after a permission error was fixed.
  @override
  Future<void> retry() async {
    await reset();
    _start();
  }

  @override
  Future<void> reset() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    _started = false;
    _categories = _models = _units = _branches = null;
    _latest = null;
    _lastError = null;
  }
}

/// The expected contents of a model's box as return-checklist components.
/// The English text is the stable key that damage reports and the return
/// check match on; the other languages are only for display.
Future<List<ItemComponent>> componentsOf(String modelId) async {
  final source = Services.catalog;
  final catalog = source.latest ?? await source.watch().first;
  final model = catalog.model(modelId);
  if (model == null) return const [];
  return [
    for (final t in model.boxContents)
      ItemComponent(name: t.en, quantity: 1, nameI18n: t),
  ];
}
