/// F7 pricing, payment plan and deposit rules. Pure Dart, whole shekels (₪).
/// No payment gateway and no card data: the app only records what the staff
/// member received at the office.
enum PaymentMethod { cash, visa }

enum PricingBlock { noPrice, badInstallments, noDays }

/// What a booking costs and how it is paid.
class PaymentQuote {
  const PaymentQuote({
    required this.method,
    required this.days,
    required this.dailyPrice,
    required this.total,
    required this.deposit,
    required this.schedule,
  });

  final PaymentMethod method;
  final int days;
  final int dailyPrice;

  /// Rent for all days: dailyPrice × days.
  final int total;

  /// Refundable deposit: 20% of the device value.
  final int deposit;

  /// Installment amounts. Cash has exactly one entry (the whole total).
  final List<int> schedule;

  int get installments => schedule.length;

  /// F7-6: what must be received before the device is handed over:
  /// Cash = total + deposit, Visa = first installment + deposit.
  int get dueAtHandover => schedule.first + deposit;

  /// Rent still to be paid after the handover (Visa installments 2..n).
  int get dueLater => total - schedule.first;
}

/// Result of settling the deposit when the device comes back (F7-9, F7-10).
class DepositSettlement {
  const DepositSettlement({
    required this.deposit,
    required this.lateDays,
    required this.lateFee,
    required this.damageCharge,
    required this.refund,
    required this.extraOwed,
  });

  final int deposit;
  final int lateDays;

  /// Late days × daily price.
  final int lateFee;
  final int damageCharge;

  /// Deposit given back to the student, never below 0.
  final int refund;

  /// Part of the deductions the deposit could not cover.
  final int extraOwed;

  int get deductions => lateFee + damageCharge;
}

class PricingRules {
  PricingRules._();

  /// F7-1: a month is 30 days.
  static const int daysPerMonth = 30;

  /// F7-2: deposit = 20% of the device value.
  static const int depositPercent = 20;

  /// F7-5: at most 12 installments.
  static const int maxInstallmentsCap = 12;

  static int total(int dailyPrice, int days) => dailyPrice * days;

  /// 20% of the device value in whole shekels (half rounds up).
  static int deposit(int deviceValue) =>
      (deviceValue * depositPercent + 50) ~/ 100;

  /// F7-5: never more installments than months of rental
  /// (ceil(days / 30)), and never more than 12.
  static int maxInstallments(int days) {
    final months = (days + daysPerMonth - 1) ~/ daysPerMonth;
    return months.clamp(1, maxInstallmentsCap);
  }

  /// F7-7: equal whole-shekel installments, the rounding remainder goes to
  /// the last one. 1,000 in 3 → 333, 333, 334.
  static List<int> splitInstallments(int total, int count) {
    final base = total ~/ count;
    return [
      for (var i = 0; i < count - 1; i++) base,
      total - base * (count - 1),
    ];
  }

  /// Why a plan cannot be built, or null when it is fine.
  static PricingBlock? validate({
    required int? dailyPrice,
    required int? deviceValue,
    required int days,
    required PaymentMethod method,
    required int installments,
  }) {
    if (dailyPrice == null || deviceValue == null || dailyPrice <= 0) {
      return PricingBlock.noPrice;
    }
    if (days < 1) return PricingBlock.noDays;
    if (method == PaymentMethod.visa &&
        (installments < 1 || installments > maxInstallments(days))) {
      return PricingBlock.badInstallments;
    }
    return null;
  }

  /// F7-3, F7-4: the price and the payment schedule for one booking.
  static PaymentQuote quote({
    required int dailyPrice,
    required int deviceValue,
    required int days,
    required PaymentMethod method,
    int installments = 1,
  }) {
    final block = validate(
      dailyPrice: dailyPrice,
      deviceValue: deviceValue,
      days: days,
      method: method,
      installments: installments,
    );
    if (block != null) throw ArgumentError('Invalid pricing input: $block');
    final sum = total(dailyPrice, days);
    final count = method == PaymentMethod.cash ? 1 : installments;
    return PaymentQuote(
      method: method,
      days: days,
      dailyPrice: dailyPrice,
      total: sum,
      deposit: deposit(deviceValue),
      schedule: splitInstallments(sum, count),
    );
  }

  /// F7-8: every late day costs the daily price.
  static int lateFee(int dailyPrice, int lateDays) => dailyPrice * lateDays;

  /// F7-9: deposit minus late days and recorded damage, never below 0.
  static DepositSettlement settle({
    required int deposit,
    required int dailyPrice,
    required int lateDays,
    int damageCharge = 0,
  }) {
    final fee = lateFee(dailyPrice, lateDays);
    final deductions = fee + damageCharge;
    final refund = deposit - deductions;
    return DepositSettlement(
      deposit: deposit,
      lateDays: lateDays,
      lateFee: fee,
      damageCharge: damageCharge,
      refund: refund > 0 ? refund : 0,
      extraOwed: refund < 0 ? -refund : 0,
    );
  }
}
