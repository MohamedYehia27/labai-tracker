import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../domain/jerusalem_time.dart';
import '../domain/pricing_rules.dart';
import '../domain/reservation_rules.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/enums.dart';
import '../models/reservation.dart';
import '../theme/app_colors.dart';
import '../widgets/messages.dart';
import '../widgets/reservation_widgets.dart';
import 'chat_screen.dart';

/// F4-7, F4-8: the booking with the student's personal QR
/// (`LABAI-R:<reservationId>`) that the staff scans at the office, the price
/// and what was paid so far. Live: it follows the reservation document.
class ReservationConfirmScreen extends StatefulWidget {
  const ReservationConfirmScreen({
    super.key,
    required this.user,
    required this.reservationId,
    this.justBooked = false,
  });

  final AppUser user;
  final String reservationId;
  final bool justBooked;

  @override
  State<ReservationConfirmScreen> createState() =>
      _ReservationConfirmScreenState();
}

class _ReservationConfirmScreenState extends State<ReservationConfirmScreen> {
  late final Stream<Reservation?> _stream =
      Services.reservations.watchOne(widget.reservationId);
  bool _busy = false;

  Future<void> _cancel(Reservation r) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.cancelBookingTitle),
        content: Text(l.cancelBookingBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.keepBooking)),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l.cancelBookingAction)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await Services.reservations.cancel(r);
      if (mounted) showMessage(context, l.bookingCancelled);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.justBooked ? l.bookingConfirmedTitle : l.bookingTitle),
        actions: [
          if (!widget.user.isStaff)
            IconButton(
              key: const Key('booking-chat'),
              tooltip: l.chatWithStaff,
              icon: const Icon(Icons.chat_bubble_outline_rounded),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ChatScreen(
                      user: widget.user,
                      studentUid: widget.user.uid,
                      attachReservationId: widget.reservationId))),
            ),
        ],
      ),
      body: StreamBuilder<Reservation?>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
                icon: Icons.error_outline_rounded,
                message: friendlyError(context, snapshot.error!));
          }
          final r = snapshot.data;
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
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
    final expired = r.isReserved && r.isExpiredAt(now);
    final status = effectiveStatus(r, now);
    final canCancel = ReservationRules.canCancel(
        status: r.status, startDate: r.startDate, now: now);
    final showQr = r.isReserved && !expired;
    final p = r.payment;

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
        const SizedBox(height: 2),
        Text(l.unitCodeLabel(r.unitCode),
            style: const TextStyle(
                color: AppColors.muted, fontWeight: FontWeight.w700)),
        const SizedBox(height: 18),
        if (showQr)
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                children: [
                  QrImageView(
                    data: r.qr,
                    size: 220,
                    version: QrVersions.auto,
                    backgroundColor: Colors.white,
                    errorCorrectionLevel: QrErrorCorrectLevel.M,
                  ),
                  const SizedBox(height: 6),
                  Text(l.showQrAtOffice,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
                          fontSize: 13)),
                ],
              ),
            ),
          )
        else
          InfoBanner(
              icon: switch (status) {
                ReservationStatus.expired => Icons.timer_off_outlined,
                ReservationStatus.cancelled => Icons.event_busy_outlined,
                ReservationStatus.active => Icons.inventory_2_outlined,
                _ => Icons.check_circle_outline_rounded,
              },
              text: switch (status) {
                ReservationStatus.expired => l.bookingExpiredNote,
                ReservationStatus.cancelled => l.bookingCancelledNote,
                ReservationStatus.active => l.bookingActiveNote,
                _ => l.bookingReturnedNote,
              }),
        const SizedBox(height: 18),
        DetailRow(
            icon: Icons.event_rounded,
            label: l.pickupDayTitle,
            value: formatDayYear(r.startDate, lang)),
        DetailRow(
            icon: Icons.event_available_rounded,
            label: l.returnDateLabel,
            value: formatDayYear(r.endDate, lang)),
        DetailRow(
            icon: Icons.timelapse_rounded,
            label: l.durationTitle,
            value: l.daysCount(r.days)),
        if (r.isReserved && !expired)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: InfoBanner(
                icon: Icons.schedule_rounded,
                text: l.pickupDeadlineNote(ReservationRules.pickupDeadlineHour)),
          ),
        const SizedBox(height: 22),
        Text(l.paymentTitle,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        PaymentSummary(plan: p, dailyPrice: r.dailyPrice, days: r.days),
        if (r.isReserved && !expired && !p.readyForHandover) ...[
          const SizedBox(height: 10),
          InfoBanner(
              icon: Icons.account_balance_wallet_outlined,
              text: l.payAtOfficeNote(formatMoney(p.dueAtHandover))),
        ],
        if (canCancel) ...[
          const SizedBox(height: 22),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.unavailable,
                minimumSize: const Size.fromHeight(52),
                side: const BorderSide(color: AppColors.unavailable)),
            onPressed: _busy ? null : () => _cancel(r),
            icon: const Icon(Icons.event_busy_outlined),
            label: Text(l.cancelBookingAction),
          ),
        ],
        if (p.method == PaymentMethod.visa)
          const SizedBox(height: 0),
      ],
    );
  }
}
