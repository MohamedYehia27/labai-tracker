import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/domain/pricing_rules.dart';

void main() {
  const daily = 15;
  const value = 4000;

  group('price and deposit (F7-1, F7-2)', () {
    test('rent is the daily price times the days', () {
      expect(PricingRules.total(daily, 60), 900);
      expect(PricingRules.total(daily, 1), 15);
      expect(PricingRules.total(daily, 180), 2700);
    });

    test('deposit is 20% of the device value', () {
      expect(PricingRules.deposit(value), 800);
      expect(PricingRules.deposit(2500), 500);
      expect(PricingRules.deposit(6500), 1300);
      expect(PricingRules.deposit(100), 20); // accessories too, no exception
    });

    test('deposit is in whole shekels', () {
      expect(PricingRules.deposit(1003), 201); // 200.6
      expect(PricingRules.deposit(1002), 200); // 200.4
    });
  });

  group('installments (F7-5, F7-7)', () {
    test('at most ceil(days / 30), never above 12', () {
      expect(PricingRules.maxInstallments(1), 1);
      expect(PricingRules.maxInstallments(30), 1);
      expect(PricingRules.maxInstallments(31), 2);
      expect(PricingRules.maxInstallments(60), 2);
      expect(PricingRules.maxInstallments(180), 6);
      expect(PricingRules.maxInstallments(365), 12);
      expect(PricingRules.maxInstallments(1000), 12);
    });

    test('the rounding remainder goes to the last installment', () {
      expect(PricingRules.splitInstallments(1000, 3), [333, 333, 334]);
      expect(PricingRules.splitInstallments(900, 2), [450, 450]);
      expect(PricingRules.splitInstallments(10, 4), [2, 2, 2, 4]);
      expect(PricingRules.splitInstallments(500, 1), [500]);
    });

    test('the installments always add up to the total', () {
      for (var total = 1; total < 400; total += 7) {
        for (var n = 1; n <= 12; n++) {
          if (total < n) continue;
          expect(PricingRules.splitInstallments(total, n).fold(0, (a, b) => a + b),
              total);
        }
      }
    });

    test('validate refuses too many installments', () {
      expect(
          PricingRules.validate(
              dailyPrice: daily,
              deviceValue: value,
              days: 60,
              method: PaymentMethod.visa,
              installments: 3),
          PricingBlock.badInstallments);
      expect(
          PricingRules.validate(
              dailyPrice: daily,
              deviceValue: value,
              days: 60,
              method: PaymentMethod.visa,
              installments: 2),
          isNull);
    });

    test('validate refuses a missing price', () {
      expect(
          PricingRules.validate(
              dailyPrice: null,
              deviceValue: null,
              days: 3,
              method: PaymentMethod.cash,
              installments: 1),
          PricingBlock.noPrice);
    });
  });

  group('worked examples of the PRD', () {
    test('60 days, cash: 900 + 800 = 1,700 at the office', () {
      final q = PricingRules.quote(
          dailyPrice: daily,
          deviceValue: value,
          days: 60,
          method: PaymentMethod.cash);
      expect(q.total, 900);
      expect(q.deposit, 800);
      expect(q.dueAtHandover, 1700);
      expect(q.schedule, [900]);
    });

    test('60 days, Visa in 2 installments of 450, first + deposit upfront', () {
      final q = PricingRules.quote(
          dailyPrice: daily,
          deviceValue: value,
          days: 60,
          method: PaymentMethod.visa,
          installments: 2);
      expect(q.schedule, [450, 450]);
      expect(q.dueAtHandover, 450 + 800);
      expect(q.dueLater, 450);
    });

    test('180 days, Visa in 6 installments of 450', () {
      final q = PricingRules.quote(
          dailyPrice: daily,
          deviceValue: value,
          days: 180,
          method: PaymentMethod.visa,
          installments: 6);
      expect(q.total, 2700);
      expect(q.schedule, [450, 450, 450, 450, 450, 450]);
      expect(q.deposit, 800);
    });

    test('10 installments for 60 days are refused', () {
      expect(
          () => PricingRules.quote(
              dailyPrice: daily,
              deviceValue: value,
              days: 60,
              method: PaymentMethod.visa,
              installments: 10),
          throwsArgumentError);
    });

    test('7 days, Visa in 1 installment pays the rent at handover', () {
      final q = PricingRules.quote(
          dailyPrice: daily,
          deviceValue: value,
          days: 7,
          method: PaymentMethod.visa,
          installments: 1);
      expect(q.total, 105);
      expect(q.dueAtHandover, 105 + 800);
    });
  });

  group('deposit settlement (F7-8, F7-9)', () {
    test('on time and undamaged: the whole 800 comes back', () {
      final s = PricingRules.settle(
          deposit: 800, dailyPrice: daily, lateDays: 0);
      expect(s.refund, 800);
      expect(s.extraOwed, 0);
    });

    test('2 late days at 15: refund 770', () {
      final s = PricingRules.settle(
          deposit: 800, dailyPrice: daily, lateDays: 2);
      expect(s.lateFee, 30);
      expect(s.refund, 770);
    });

    test('damage is deducted too', () {
      final s = PricingRules.settle(
          deposit: 800, dailyPrice: daily, lateDays: 1, damageCharge: 200);
      expect(s.deductions, 215);
      expect(s.refund, 585);
    });

    test('deductions above the deposit leave refund 0 and an amount owed', () {
      final s = PricingRules.settle(
          deposit: 800, dailyPrice: daily, lateDays: 0, damageCharge: 1000);
      expect(s.refund, 0);
      expect(s.extraOwed, 200);
    });
  });
}
