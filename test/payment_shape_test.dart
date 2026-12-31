import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/domain/pricing_rules.dart';
import 'package:labai_tracker/models/payment_plan.dart';

/// firestore.rules (priceOk) accepts a new booking only when its payment has
/// exactly this shape and these numbers. The app must write the same.
void main() {
  test('the payment the app writes has the shape and amounts the rules expect',
      () {
    final q = PricingRules.quote(
        dailyPrice: 15,
        deviceValue: 5000,
        days: 62,
        method: PaymentMethod.visa,
        installments: 3);
    final m = PaymentPlan.fromQuote(q).toMap();
    expect(
        m.keys.toSet(),
        {
          'method', 'totalAmount', 'depositAmount', 'installments',
          'schedule', 'depositPaid', 'depositRefund', 'payments',
        });
    expect(m['method'], 'visa');
    expect(m['totalAmount'], 930);
    expect(m['depositAmount'], 1000);
    expect(m['installments'], 3);
    expect(m['depositPaid'], false);
    expect(m['depositRefund'], isNull);
    expect(m['payments'], isEmpty);
    final s = (m['schedule'] as List).cast<Map<String, dynamic>>();
    expect([for (final i in s) i['amount']], [310, 310, 310]);
    for (var i = 0; i < s.length; i++) {
      expect(s[i].keys.toSet(), {'number', 'amount', 'paid', 'paidAt'});
      expect(s[i]['number'], i + 1);
      expect(s[i]['paid'], false);
      expect(s[i]['paidAt'], isNull);
    }
  });

  test('uneven split and deposit rounding match the rules', () {
    final q = PricingRules.quote(
        dailyPrice: 15,
        deviceValue: 5000,
        days: 31,
        method: PaymentMethod.visa,
        installments: 2);
    expect(q.schedule, [232, 233]); // total 465: remainder on the last one
    expect(PricingRules.deposit(5000), 1000);
    expect(PricingRules.deposit(7005), 1401); // 1401.0 ; half rounds up
    expect(PricingRules.deposit(7002), 1400);
  });
}
