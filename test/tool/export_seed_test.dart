import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/data/catalog_seed.dart';

/// Not a real test: regenerates scripts/seed_catalog_data.json from
/// lib/data/catalog_seed.dart. Run it after editing the seed data.
void main() {
  test('export catalog seed to scripts/seed_catalog_data.json', () {
    final docs = buildCatalogSeed();
    final json = [
      for (final d in docs)
        {'collection': d.collection, 'id': d.id, 'data': d.data},
    ];
    File('scripts/seed_catalog_data.json').writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert(json),
        encoding: utf8);
    final ids = docs.map((d) => '${d.collection}/${d.id}').toSet();
    expect(ids.length, docs.length, reason: 'document ids must be unique');
  });
}
