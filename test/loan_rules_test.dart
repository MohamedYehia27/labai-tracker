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

  group('dueDate', () {
    final start = DateTime(2026, 12, 14, 10);

    test('kits are borrowed for 48 hours', () {
      expect(LoanRules.dueDate(ItemCategory.kit, start),
          DateTime(2026, 12, 16, 10));
    });

    test('laptops are borrowed for 24 hours', () {
      expect(LoanRules.dueDate(ItemCategory.laptop, start),
          DateTime(2026, 12, 15, 10));
    });
  });

  group('borrowBlockReason (FR-6)', () {
    test('allows an available kit under the limit', () {
      expect(
        LoanRules.borrowBlockReason(
            status: ItemStatus.available, needsApproval: false, activeLoans: 2),
        isNull,
      );
    });

    test('refuses an item that is not available', () {
      expect(
        LoanRules.borrowBlockReason(
            status: ItemStatus.borrowed, needsApproval: false, activeLoans: 0),
        contains('not available'),
      );
    });

    test('refuses items that need staff approval', () {
      expect(
        LoanRules.borrowBlockReason(
            status: ItemStatus.available, needsApproval: true, activeLoans: 0),
        contains('staff approval'),
      );
    });

    test('refuses a fourth active loan', () {
      expect(
        LoanRules.borrowBlockReason(
            status: ItemStatus.available,
            needsApproval: false,
            activeLoans: LoanRules.maxActiveLoans),
        contains('maximum'),
      );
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
      for (final s in ItemStatus.values) {
        expect(ItemStatusX.fromKey(s.key), s);
      }
      for (final s in LoanStatus.values) {
        expect(LoanStatusX.fromKey(s.key), s);
      }
      for (final c in ItemCategory.values) {
        expect(ItemCategoryX.fromKey(c.key), c);
      }
    });
  });
}
