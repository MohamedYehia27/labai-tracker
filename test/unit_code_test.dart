// ignore_for_file: prefer_const_constructors
import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/app/services.dart';
import 'package:labai_tracker/data/catalog_repository.dart';
import 'package:labai_tracker/data/unit_lookup.dart';
import 'package:labai_tracker/domain/loan_rules.dart';
import 'package:labai_tracker/models/catalog.dart';

class _Catalog implements CatalogSource {
  _Catalog(this.catalog);

  final Catalog catalog;

  @override
  Catalog? get latest => catalog;

  @override
  Object? get lastError => null;

  @override
  Stream<Catalog> watch() => const Stream.empty();

  @override
  Future<void> retry() async {}

  @override
  Future<void> reset() async {}
}

EquipmentUnit _unit(String id) => EquipmentUnit(
    id: id,
    modelId: 'm',
    configName: '',
    branchId: 'lab',
    status: UnitStatus.available,
    qrCode: 'LABAI:$id');

void main() {
  const ids = ['dell-xps-15-05', 'L-07'];

  test('upper case, LABAI: prefix and spaces all find the stored id', () {
    for (final raw in [
      'dell-xps-15-05',
      'DELL-XPS-15-05',
      'LABAI:dell-xps-15-05',
      'labai:DELL-XPS-15-05',
      '  Dell-Xps-15-05 ',
    ]) {
      expect(LoanRules.matchUnitId(raw, ids), 'dell-xps-15-05', reason: raw);
    }
    expect(LoanRules.matchUnitId('l-07', ids), 'L-07');
    expect(LoanRules.matchUnitId('LABAI:L-07', ids), 'L-07');
  });

  test('an unknown code finds nothing', () {
    expect(LoanRules.matchUnitId('DELL-XPS-15-99', ids), isNull);
    expect(LoanRules.matchUnitId('', ids), isNull);
  });

  test('resolveUnitId (single, group handover and sticker scan) uses the catalog',
      () async {
    Services.catalog = _Catalog(Catalog(
        categories: [],
        models: [],
        units: [_unit('dell-xps-15-05'), _unit('L-07')],
        branches: []));
    expect(await resolveUnitId('DELL-XPS-15-05'), 'dell-xps-15-05');
    expect(await resolveUnitId('LABAI:dell-xps-15-05'), 'dell-xps-15-05');
    expect(await resolveUnitId('l-07'), 'L-07');
    expect(await resolveUnitId('nope-01'), isNull);
  });
}
