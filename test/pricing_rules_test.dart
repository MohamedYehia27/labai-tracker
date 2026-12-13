import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/domain/pricing_rules.dart';
import 'package:labai_tracker/models/payment_plan.dart';

void main() {
  const daily = 15;
  const value = 4000;

  group('price and deposit (F7-1, F7-2)', () {
    test('rent is the daily price times the days', () {
      expect(PricingRules.total(daily, 60), 900);
      expect(PricingRules.total(daily, 1), 15);
      expect(PricingRules.total(daily, 180), 2700);
    });

    test('deposit tiers are student-friendly: 50 to 200 ILS', () {
      expect(PricingRules.deposit(150), 50);
      expect(PricingRules.deposit(600), 50);
      expect(PricingRules.deposit(999), 50);
      expect(PricingRules.deposit(1000), 100);
      expect(PricingRules.deposit(2500), 100);
      expect(PricingRules.deposit(value), 150);
      expect(PricingRules.deposit(5999), 150);
      expect(PricingRules.deposit(6000), 200);
      expect(PricingRules.deposit(16000), 200);
    });

    test('cheap accessories have no deposit', () {
      expect(PricingRules.deposit(40), 0); // cable
      expect(PricingRules.deposit(100), 0); // sensor
      expect(PricingRules.deposit(149), 0);
    });

    test('the deposit never exceeds 200 ILS', () {
      for (var v = 0; v < 100000; v += 137) {
        expect(PricingRules.deposit(v), inInclusiveRange(0, 200));
      }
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
    test('60 days, cash: 900 + 150 = 1,050 at the office', () {
      final q = PricingRules.quote(
          dailyPrice: daily,
          deviceValue: value,
          days: 60,
          method: PaymentMethod.cash);
      expect(q.total, 900);
      expect(q.deposit, 150);
      expect(q.dueAtHandover, 1050);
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
      expect(q.dueAtHandover, 450 + 150);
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
      expect(q.deposit, 150);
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

    test('a cheap accessory has no deposit: only the rent is due', () {
      final q = PricingRules.quote(
          dailyPrice: 1,
          deviceValue: 40,
          days: 5,
          method: PaymentMethod.cash);
      expect(q.deposit, 0);
      expect(q.dueAtHandover, 5);
    });

    test('a cheap accessory plan is ready for handover once rent is paid', () {
      final q = PricingRules.quote(
          dailyPrice: 1,
          deviceValue: 40,
          days: 5,
          method: PaymentMethod.cash);
      final plan = PaymentPlan.fromQuote(q);
      expect(plan.readyForHandover, isFalse);
      final paid = PaymentPlan(
        method: plan.method,
        totalAmount: plan.totalAmount,
        depositAmount: plan.depositAmount,
        schedule: const [Installment(number: 1, amount: 5, paid: true)],
      );
      expect(paid.readyForHandover, isTrue);
    });

    test('7 days, Visa in 1 installment pays the rent at handover', () {
      final q = PricingRules.quote(
          dailyPrice: daily,
          deviceValue: value,
          days: 7,
          method: PaymentMethod.visa,
          installments: 1);
      expect(q.total, 105);
      expect(q.dueAtHandover, 105 + 150);
    });
  });

  group('deposit settlement (F7-8, F7-9)', () {
    test('on time and undamaged: the whole deposit comes back', () {
      final s = PricingRules.settle(
          deposit: 150, dailyPrice: daily, lateDays: 0);
      expect(s.refund, 150);
      expect(s.extraOwed, 0);
    });

    test('2 late days at 15: refund 120', () {
      final s = PricingRules.settle(
          deposit: 150, dailyPrice: daily, lateDays: 2);
      expect(s.lateFee, 30);
      expect(s.refund, 120);
    });

    test('damage is deducted too', () {
      final s = PricingRules.settle(
          deposit: 150, dailyPrice: daily, lateDays: 1, damageCharge: 100);
      expect(s.deductions, 115);
      expect(s.refund, 35);
    });

    test('deductions above the deposit leave refund 0 and an amount owed', () {
      final s = PricingRules.settle(
          deposit: 150, dailyPrice: daily, lateDays: 0, damageCharge: 1000);
      expect(s.refund, 0);
      expect(s.extraOwed, 850);
    });
  });
}
