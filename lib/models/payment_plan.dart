import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/pricing_rules.dart';

/// One installment of the rent. Cash has exactly one (the whole total).
class Installment {
  const Installment({
    required this.number,
    required this.amount,
    this.paid = false,
    this.paidAt,
  });

  final int number;
  final int amount;
  final bool paid;
  final DateTime? paidAt;

  factory Installment.fromMap(Map<String, dynamic> m) => Installment(
        number: (m['number'] as num?)?.toInt() ?? 1,
        amount: (m['amount'] as num?)?.toInt() ?? 0,
        paid: m['paid'] as bool? ?? false,
        paidAt: (m['paidAt'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toMap() => {
        'number': number,
        'amount': amount,
        'paid': paid,
        'paidAt': paidAt == null ? null : Timestamp.fromDate(paidAt!),
      };
}

/// A payment the staff member recorded at the office.
/// No card data is ever stored, only amounts and who recorded them.
class PaymentRecord {
  const PaymentRecord({
    required this.kind,
    required this.amount,
    required this.at,
    required this.by,
  });

  /// `installment`, `deposit` or `refund`.
  final String kind;
  final int amount;
  final DateTime at;
  final String by;

  factory PaymentRecord.fromMap(Map<String, dynamic> m) => PaymentRecord(
        kind: m['kind'] as String? ?? '',
        amount: (m['amount'] as num?)?.toInt() ?? 0,
        at: (m['at'] as Timestamp?)?.toDate() ?? DateTime.now(),
        by: m['by'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'kind': kind,
        'amount': amount,
        'at': Timestamp.fromDate(at),
        'by': by,
      };
}

/// The price and payment state of one reservation (F7). Stored in the
/// `payment` field of the reservation document.
class PaymentPlan {
  const PaymentPlan({
    required this.method,
    required this.totalAmount,
    required this.depositAmount,
    required this.schedule,
    this.depositPaid = false,
    this.depositRefund,
    this.payments = const [],
  });

  final PaymentMethod method;
  final int totalAmount;
  final int depositAmount;
  final List<Installment> schedule;
  final bool depositPaid;

  /// Set when the device came back and the deposit was settled.
  final int? depositRefund;
  final List<PaymentRecord> payments;

  int get installments => schedule.length;

  /// What the student pays at the office before the handover (F7-6).
  int get dueAtHandover => schedule.first.amount + depositAmount;

  /// F5-3: the handover needs the first installment and the deposit.
  bool get readyForHandover =>
      schedule.first.paid && (depositAmount == 0 || depositPaid);

  int get paidRent =>
      schedule.where((i) => i.paid).fold(0, (acc, i) => acc + i.amount);

  /// Rent still unpaid (Visa installments the staff has not recorded yet).
  int get unpaidRent => totalAmount - paidRent;

  Installment? get nextUnpaid =>
      schedule.where((i) => !i.paid).firstOrNull;

  factory PaymentPlan.fromQuote(PaymentQuote q) => PaymentPlan(
        method: q.method,
        totalAmount: q.total,
        depositAmount: q.deposit,
        schedule: [
          for (var i = 0; i < q.schedule.length; i++)
            Installment(number: i + 1, amount: q.schedule[i]),
        ],
      );

  factory PaymentPlan.fromMap(Map<String, dynamic> m) => PaymentPlan(
        method: m['method'] == 'visa' ? PaymentMethod.visa : PaymentMethod.cash,
        totalAmount: (m['totalAmount'] as num?)?.toInt() ?? 0,
        depositAmount: (m['depositAmount'] as num?)?.toInt() ?? 0,
        schedule: ((m['schedule'] as List?) ?? const [])
            .map((e) => Installment.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        depositPaid: m['depositPaid'] as bool? ?? false,
        depositRefund: (m['depositRefund'] as num?)?.toInt(),
        payments: ((m['payments'] as List?) ?? const [])
            .map((e) =>
                PaymentRecord.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  Map<String, dynamic> toMap() => {
        'method': method.name,
        'totalAmount': totalAmount,
        'depositAmount': depositAmount,
        'installments': schedule.length,
        'schedule': schedule.map((i) => i.toMap()).toList(),
        'depositPaid': depositPaid,
        'depositRefund': depositRefund,
        'payments': payments.map((p) => p.toMap()).toList(),
      };
}
