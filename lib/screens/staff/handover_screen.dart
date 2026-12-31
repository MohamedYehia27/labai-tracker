import 'package:flutter/material.dart';

import '../../app/services.dart';
import '../../domain/format.dart';
import '../../domain/jerusalem_time.dart';
import '../../domain/loan_rules.dart';
import '../../l10n/l10n.dart';
import '../../models/app_user.dart';
import '../../models/enums.dart';
import '../../models/reservation.dart';
import '../../theme/app_colors.dart';
import '../../widgets/messages.dart';
import '../../widgets/primary_cta_button.dart';
import '../../widgets/reservation_widgets.dart';
import '../../data/unit_lookup.dart';
import '../scan_screen.dart';

/// F5-3 to F5-6: the staff opened a student's reservation QR. Step 1: record
/// the payment due at the office (F7-6). Step 2: scan the device sticker; it
/// must be the reserved unit or another free unit of the same model.
class HandoverScreen extends StatefulWidget {
  const HandoverScreen(
      {super.key, required this.user, required this.reservationId});

  final AppUser user;
  final String reservationId;

  @override
  State<HandoverScreen> createState() => _HandoverScreenState();
}

class _HandoverScreenState extends State<HandoverScreen> {
  late final Stream<Reservation?> _stream =
      Services.reservations.watchOne(widget.reservationId);
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, {String? done}) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted && done != null) showMessage(context, done);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _recordPayment(Reservation r) => _run(
        () => Services.reservations.recordPayment(
          reservationId: r.id,
          staffUid: widget.user.uid,
          installments: const [1],
          deposit: true,
        ),
        done: context.l10n.paymentRecorded,
      );

  Future<void> _scanDevice(Reservation r) async {
    final raw = await Navigator.of(context).push<String>(MaterialPageRoute(
      builder: (_) => ScanScreen(
        title: context.l10n.scanDeviceTitle,
        hint: context.l10n.scanDeviceHint(r.unitCode),
      ),
    ));
    if (raw == null || !mounted) return;
    final resolved = await resolveUnitId(raw);
    if (!mounted) return;
    if (resolved == null) {
      showMessage(
          context, context.l10n.codeNotRecognised(LoanRules.normalizeCode(raw)),
          error: true);
      return;
    }
    final code = resolved;
    await _run(() async {
      await Services.reservations.handOver(
        reservationId: r.id,
        scannedUnitId: code,
        staffUid: widget.user.uid,
      );
      if (!mounted) return;
      final swapped = code != r.unitId;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.check_circle_outline_rounded,
              size: 40, color: AppColors.teal),
          title: Text(context.l10n.handoverDone),
          content: Text(swapped
              ? context.l10n.handoverDoneSwapped(code)
              : context.l10n.handoverDoneBody(code)),
          actions: [
            FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(context.l10n.close)),
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.handoverTitle)),
      body: StreamBuilder<Reservation?>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
                icon: Icons.error_outline_rounded,
                message: friendlyError(context, snapshot.error!));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final r = snapshot.data;
          if (r == null) {
            return EmptyState(
                icon: Icons.search_off_rounded, message: l.errReservationNotFound);
          }
          return _body(context, r);
        },
      ),
    );
  }

  Widget _body(BuildContext context, Reservation r) {
    final l = context.l10n;
    final lang = context.lang;
    final now = JerusalemTime.now();
    final status = effectiveStatus(r, now);
    final ready = r.payment.readyForHandover;
    final usable = status == r.status && r.isReserved;
    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
          20, 8, 20, MediaQuery.paddingOf(context).bottom + 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(r.titleFor(lang),
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800)),
            ),
            ReservationStatusBadge(status: status),
          ],
        ),
        const SizedBox(height: 14),
        DetailRow(
            icon: Icons.person_outline_rounded,
            label: l.studentLabel,
            value: r.userName),
        DetailRow(
            icon: Icons.qr_code_2_rounded,
            label: l.reservedUnitLabel,
            value: r.unitCode),
        DetailRow(
            icon: Icons.event_rounded,
            label: l.pickupDayTitle,
            value: formatDayYear(r.startDate, lang)),
        DetailRow(
            icon: Icons.event_available_rounded,
            label: l.returnDateLabel,
            value: formatDayYear(r.endDate, lang)),
        const SizedBox(height: 18),
        Text(l.step1Payment,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        PaymentSummary(plan: r.payment, dailyPrice: r.dailyPrice, days: r.days),
        const SizedBox(height: 12),
        if (!usable)
          InfoBanner(
              icon: Icons.block_rounded,
              text: status == ReservationStatus.expired
                  ? l.errExpired
                  : l.errNotReserved)
        else if (!ready)
          FilledButton.icon(
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                backgroundColor: AppColors.teal),
            onPressed: _busy ? null : () => _recordPayment(r),
            icon: const Icon(Icons.payments_outlined),
            label: Text(l.recordPaymentButton(formatMoney(r.payment.dueAtHandover))),
          )
        else
          InfoBanner(
              icon: Icons.check_circle_outline_rounded, text: l.paymentRecorded),
        const SizedBox(height: 22),
        Text(l.step2Device,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(l.step2Explain,
            style: const TextStyle(
                color: AppColors.muted, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        PrimaryCtaButton(
          label: l.scanDeviceButton,
          icon: Icons.qr_code_scanner,
          busy: _busy,
          onPressed: usable && ready ? () => _scanDevice(r) : null,
        ),
        if (usable && !ready)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(l.errPaymentNotRecorded,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.unavailable, fontWeight: FontWeight.w700)),
          ),
      ],
    );
  }
}
