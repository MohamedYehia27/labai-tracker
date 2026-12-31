import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/domain/loan_rules.dart';
import 'package:labai_tracker/models/enums.dart';
import 'package:labai_tracker/models/item_component.dart';

void main() {
  group('normalizeCode (FR-5)', () {
    test('strips the QR prefix, spaces and case', () {
      expect(LoanRules.normalizeCode('LABAI:A-03'), 'A-03');
      expect(LoanRules.normalizeCode('  a-03 '), 'A-03');
      expect(LoanRules.normalizeCode('labai:h-11'), 'H-11');
    });
  });

  group('canReportDamage (FR-13)', () {
    final borrowedAt = DateTime(2026, 12, 14, 10);

    test('is open inside the first 24 hours', () {
      expect(
          LoanRules.canReportDamage(
              borrowedAt, borrowedAt.add(const Duration(hours: 23))),
          isTrue);
    });

    test('is closed at exactly 24 hours and after', () {
      expect(
          LoanRules.canReportDamage(
              borrowedAt, borrowedAt.add(const Duration(hours: 24))),
          isFalse);
      expect(
          LoanRules.canReportDamage(
              borrowedAt, borrowedAt.add(const Duration(days: 3))),
          isFalse);
    });
  });

  group('evaluateReturn', () {
    const expected = [
      ItemComponent(name: 'לוח', quantity: 1),
      ItemComponent(name: 'חיישן', quantity: 2),
      ItemComponent(name: 'כבלים', quantity: 20),
    ];

    test('a full kit is complete', () {
      final outcome = LoanRules.evaluateReturn(
        expected: expected,
        confirmed: {'לוח', 'חיישן', 'כבלים'},
      );
      expect(outcome.complete, isTrue);
      expect(outcome.missing, isEmpty);
    });

    test('a missing component goes to review and is charged', () {
      final outcome = LoanRules.evaluateReturn(
        expected: expected,
        confirmed: {'לוח', 'כבלים'},
      );
      expect(outcome.complete, isFalse);
      expect(outcome.missing, ['חיישן']);
      expect(outcome.charged, ['חיישן']);
    });

    test('a component reported within 24 hours is not charged', () {
      final outcome = LoanRules.evaluateReturn(
        expected: expected,
        confirmed: {'לוח', 'כבלים'},
        reportedPreExisting: {'חיישן'},
      );
      expect(outcome.missing, ['חיישן']);
      expect(outcome.charged, isEmpty);
    });
  });

  group('enum keys match Firestore values', () {
    test('round trip', () {
      for (final s in ReservationStatus.values) {
        expect(ReservationStatusX.fromKey(s.key), s);
      }
    });
  });
}
