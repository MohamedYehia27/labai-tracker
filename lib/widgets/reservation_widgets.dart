import 'package:flutter/material.dart';

import '../domain/format.dart';
import '../domain/pricing_rules.dart';
import '../l10n/l10n.dart';
import '../models/enums.dart';
import '../models/payment_plan.dart';
import '../models/reservation.dart';
import '../theme/app_colors.dart';
import 'status_badge.dart';

/// A reserved booking past its pickup deadline shows as expired even before
/// any client has written the change (F6-1).
ReservationStatus effectiveStatus(Reservation r, DateTime nowJerusalem) =>
    r.isReserved && r.isExpiredAt(nowJerusalem)
        ? ReservationStatus.expired
        : r.status;

String reservationStatusText(AppLocalizations l, ReservationStatus s) =>
    switch (s) {
      ReservationStatus.reserved => l.loanReserved,
      ReservationStatus.active => l.loanActive,
      ReservationStatus.returned => l.loanReturned,
      ReservationStatus.cancelled => l.statusCancelled,
      ReservationStatus.expired => l.statusExpired,
    };

class ReservationStatusBadge extends StatelessWidget {
  const ReservationStatusBadge({super.key, required this.status});

  final ReservationStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      ReservationStatus.reserved => AppColors.teal,
      ReservationStatus.active => AppColors.lowStock,
      ReservationStatus.returned => AppColors.available,
      ReservationStatus.cancelled => AppColors.muted,
      ReservationStatus.expired => AppColors.unavailable,
    };
    return StatusBadge(
        label: reservationStatusText(context.l10n, status), color: color);
  }
}

/// A banner with an icon, for notes and empty-ish states.
class InfoBanner extends StatelessWidget {
  const InfoBanner({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.sand.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13, height: 1.35)),
            ),
          ],
        ),
      );
}

class DetailRow extends StatelessWidget {
  const DetailRow(
      {super.key, required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.onTint),
            const SizedBox(width: 10),
            Expanded(
                child: Text(label,
                    style: const TextStyle(
                        color: AppColors.muted, fontWeight: FontWeight.w600))),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      );
}

/// Price, deposit and installments with what was already paid (F7-4, F7-6).
class PaymentSummary extends StatelessWidget {
  const PaymentSummary({
    super.key,
    required this.plan,
    required this.dailyPrice,
    required this.days,
  });

  final PaymentPlan plan;
  final int dailyPrice;
  final int days;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget line(String label, String value, {Widget? trailing, bool bold = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                  child: Text(label,
                      style: TextStyle(
                          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                          color: bold ? AppColors.ink : AppColors.muted))),
              Text(value,
                  style: TextStyle(
                      fontWeight: FontWeight.w800, fontSize: bold ? 16 : 14)),
              if (trailing != null) ...[const SizedBox(width: 8), trailing],
            ],
          ),
        );
    Widget paid(bool done) => Icon(
        done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
        size: 20,
        color: done ? AppColors.available : AppColors.muted);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          line(
              plan.method == PaymentMethod.cash ? l.payCash : l.payVisa,
              '${l.priceRent(formatMoney(dailyPrice), days)}: ${formatMoney(plan.totalAmount)}'),
          const Divider(height: 16),
          for (final i in plan.schedule)
            line(
                plan.schedule.length == 1
                    ? l.rentLabel
                    : l.installmentNumber(i.number, plan.schedule.length),
                formatMoney(i.amount),
                trailing: paid(i.paid)),
          if (plan.depositAmount > 0)
            line(l.priceDeposit, formatMoney(plan.depositAmount),
                trailing: paid(plan.depositPaid))
          else
            line(l.priceDeposit, l.noDeposit),
          if (plan.depositRefund != null) ...[
            const Divider(height: 16),
            line(l.depositRefunded, formatMoney(plan.depositRefund!), bold: true),
          ],
        ],
      ),
    );
  }
}
