import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/data/catalog_seed.dart';

/// Every model of the initial catalog data must have a positive whole-shekel
/// daily price and device value; a model without a price cannot be booked.
void main() {
  test('every seed model has a daily price and a device value', () {
    final models = buildCatalogSeed().where((d) => d.collection == 'models');
    expect(models, isNotEmpty);
    for (final m in models) {
      final daily = m.data['dailyPrice'];
      final value = m.data['deviceValue'];
      expect(daily, isA<int>(), reason: '${m.id}: dailyPrice must be an int');
      expect(value, isA<int>(), reason: '${m.id}: deviceValue must be an int');
      expect(daily as int, greaterThan(0), reason: '${m.id}: dailyPrice is 0');
      expect(value as int, greaterThan(0), reason: '${m.id}: deviceValue is 0');
    }
  });
}
