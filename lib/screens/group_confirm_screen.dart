import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../domain/jerusalem_time.dart';
import '../domain/reservation_rules.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/reservation.dart';
import '../theme/app_colors.dart';
import '../widgets/messages.dart';
import '../widgets/reservation_widgets.dart';
import 'reservation_confirm_screen.dart';

/// F10: a basket booking with ONE QR (`LABAI-G:<groupId>`) for all devices,
/// the devices with their status, and the totals. Tap a device for its own
/// page (payment details, cancelling that one device).
class GroupConfirmScreen extends StatefulWidget {
  const GroupConfirmScreen({
    super.key,
    required this.user,
    required this.groupId,
    this.justBooked = false,
  });

  final AppUser user;
  final String groupId;
  final bool justBooked;

  @override
  State<GroupConfirmScreen> createState() => _GroupConfirmScreenState();
}

class _GroupConfirmScreenState extends State<GroupConfirmScreen> {
  late final Stream<List<Reservation>> _stream = Services.reservations
      .watchGroup(widget.groupId,
          uid: widget.user.isStaff ? null : widget.user.uid);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.justBooked
              ? l.groupBookingConfirmed
              : l.groupBookingTitle)),
      body: StreamBuilder<List<Reservation>>(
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
          final list = snapshot.data!;
          if (list.isEmpty) {
            return EmptyState(
                icon: Icons.search_off_rounded, message: l.groupNotFound);
          }
          return _body(context, list);
        },
      ),
    );
  }

  Widget _body(BuildContext context, List<Reservation> list) {
    final l = context.l10n;
    final lang = context.lang;
    final now = JerusalemTime.now();
    final first = list.first;
    final showQr = list.any((r) => r.isReserved && !r.isExpiredAt(now));
    final rent = list.fold<int>(0, (s, r) => s + r.payment.totalAmount);
    final deposit = list.fold<int>(0, (s, r) => s + r.payment.depositAmount);
    final dueNow = list
        .where((r) => !r.payment.readyForHandover)
        .fold<int>(0, (s, r) => s + r.payment.dueAtHandover);

    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
          20, 8, 20, MediaQuery.paddingOf(context).bottom + 28),
      children: [
        Text(l.groupBadge(list.length),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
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
                    key: const Key('group-qr'),
                    data: ReservationRules.groupQrFor(widget.groupId),
                    size: 220,
                    version: QrVersions.auto,
                    backgroundColor: Colors.white,
                    errorCorrectionLevel: QrErrorCorrectLevel.M,
                  ),
                  const SizedBox(height: 6),
                  Text(l.groupQrNote,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
                          fontSize: 13)),
                ],
              ),
            ),
          ),
        const SizedBox(height: 18),
        DetailRow(
            icon: Icons.event_rounded,
            label: l.pickupDayTitle,
            value: formatDayYear(first.startDate, lang)),
        DetailRow(
            icon: Icons.event_available_rounded,
            label: l.returnDateLabel,
            value: formatDayYear(first.endDate, lang)),
        DetailRow(
            icon: Icons.timelapse_rounded,
            label: l.durationTitle,
            value: l.daysCount(first.days)),
        if (showQr)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: InfoBanner(
                icon: Icons.schedule_rounded,
                text:
                    l.pickupDeadlineNote(ReservationRules.pickupDeadlineHour)),
          ),
        const SizedBox(height: 22),
        Text(l.cartDevicesHeading(list.length),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        for (final r in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                key: Key('group-device-${r.id}'),
                title: Text(r.titleFor(lang),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(l.unitCodeLabel(r.unitCode)),
                trailing:
                    ReservationStatusBadge(status: effectiveStatus(r, now)),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ReservationConfirmScreen(
                      user: widget.user, reservationId: r.id),
                )),
              ),
            ),
          ),
        const SizedBox(height: 14),
        Text(l.groupTotalLabel,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        _line(l.cartTotalRent, formatMoney(rent)),
        _line(l.cartTotalDeposit, formatMoney(deposit)),
        const Divider(height: 18),
        _line(l.cartGrandTotal, formatMoney(rent + deposit), bold: true),
        if (showQr && dueNow > 0) ...[
          const SizedBox(height: 10),
          InfoBanner(
              icon: Icons.account_balance_wallet_outlined,
              text: l.payAtOfficeNote(formatMoney(dueNow))),
        ],
      ],
    );
  }

  Widget _line(String label, String value, {bool bold = false}) => Padding(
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
                    fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
                    fontSize: bold ? 17 : 14)),
          ],
        ),
      );
}
