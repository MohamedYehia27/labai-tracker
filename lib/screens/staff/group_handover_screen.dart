import 'package:flutter/material.dart';

import '../../app/services.dart';
import '../../domain/format.dart';
import '../../domain/jerusalem_time.dart';
import '../../domain/loan_rules.dart';
import '../../l10n/l10n.dart';
import '../../models/app_user.dart';
import '../../models/reservation.dart';
import '../../theme/app_colors.dart';
import '../../widgets/messages.dart';
import '../../widgets/primary_cta_button.dart';
import '../../widgets/reservation_widgets.dart';
import '../../data/unit_lookup.dart';
import '../scan_screen.dart';

/// F10: the staff scanned a group QR (`LABAI-G:<id>`). All the student's
/// devices of that basket: record the payment for all, scan the sticker of
/// each device, then hand them all over together in one step.
class GroupHandoverScreen extends StatefulWidget {
  const GroupHandoverScreen(
      {super.key, required this.user, required this.groupId});

  final AppUser user;
  final String groupId;

  @override
  State<GroupHandoverScreen> createState() => _GroupHandoverScreenState();
}

class _GroupHandoverScreenState extends State<GroupHandoverScreen> {
  late final Stream<List<Reservation>> _stream =
      Services.reservations.watchGroup(widget.groupId);

  /// reservation id -> unit code scanned for it
  final Map<String, String> _scanned = {};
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

  Future<void> _recordAll(List<Reservation> todo) => _run(
        () => Services.reservations.recordPayments(
          reservationIds: [for (final r in todo) r.id],
          staffUid: widget.user.uid,
          installments: const [1],
          deposit: true,
        ),
        done: context.l10n.paymentRecorded,
      );

  Future<void> _scan(Reservation r) async {
    final raw = await Navigator.of(context).push<String>(MaterialPageRoute(
      builder: (_) => ScanScreen(
        title: context.l10n.scanDeviceTitle,
        hint: context.l10n.scanDeviceHint(r.unitCode),
      ),
    ));
    if (raw == null || !mounted) return;
    final code = await resolveUnitId(raw);
    if (!mounted) return;
    if (code == null) {
      showMessage(
          context, context.l10n.codeNotRecognised(LoanRules.normalizeCode(raw)),
          error: true);
      return;
    }
    final usedBy = _scanned.entries
        .where((e) => e.value == code && e.key != r.id)
        .firstOrNull;
    if (usedBy != null) {
      showMessage(context, context.l10n.errDuplicateUnit, error: true);
      return;
    }
    setState(() => _scanned[r.id] = code);
  }

  Future<void> _handOver(List<Reservation> ready) => _run(() async {
        await Services.reservations.handOverGroup(
          scanned: {for (final r in ready) r.id: _scanned[r.id]!},
          staffUid: widget.user.uid,
        );
        if (!mounted) return;
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            icon: const Icon(Icons.check_circle_outline_rounded,
                size: 40, color: AppColors.teal),
            title: Text(context.l10n.groupHandoverDone),
            content: Text(context.l10n.groupHandoverDoneBody(ready.length)),
            actions: [
              FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.l10n.close)),
            ],
          ),
        );
        if (mounted) Navigator.of(context).pop();
      });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.groupHandoverTitle)),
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
          if (snapshot.data!.isEmpty) {
            return EmptyState(
                icon: Icons.search_off_rounded, message: l.groupNotFound);
          }
          return _body(context, snapshot.data!);
        },
      ),
    );
  }

  Widget _body(BuildContext context, List<Reservation> all) {
    final l = context.l10n;
    final lang = context.lang;
    final now = JerusalemTime.now();
    final first = all.first;
    // Only devices still waiting for pickup are handled here.
    final ready = [
      for (final r in all)
        if (r.isReserved && !r.isExpiredAt(now)) r,
    ];
    final paymentTodo = [
      for (final r in ready)
        if (!r.payment.readyForHandover) r,
    ];
    final allPaid = ready.isNotEmpty && paymentTodo.isEmpty;
    final allScanned =
        ready.isNotEmpty && ready.every((r) => _scanned[r.id] != null);
    final dueNow =
        paymentTodo.fold<int>(0, (s, r) => s + r.payment.dueAtHandover);

    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
          20, 8, 20, MediaQuery.paddingOf(context).bottom + 28),
      children: [
        Text(l.groupBadge(all.length),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        DetailRow(
            icon: Icons.person_outline_rounded,
            label: l.studentLabel,
            value: first.userName),
        DetailRow(
            icon: Icons.event_rounded,
            label: l.pickupDayTitle,
            value: formatDayYear(first.startDate, lang)),
        DetailRow(
            icon: Icons.event_available_rounded,
            label: l.returnDateLabel,
            value: formatDayYear(first.endDate, lang)),
        const SizedBox(height: 18),
        Text(l.groupPaymentsHeading,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        if (ready.isEmpty)
          InfoBanner(icon: Icons.block_rounded, text: l.errNotReserved)
        else if (allPaid)
          InfoBanner(
              icon: Icons.check_circle_outline_rounded, text: l.paymentRecorded)
        else
          FilledButton.icon(
            key: const Key('record-all'),
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                backgroundColor: AppColors.teal),
            onPressed: _busy ? null : () => _recordAll(paymentTodo),
            icon: const Icon(Icons.payments_outlined),
            label: Text(l.groupRecordPayment(formatMoney(dueNow))),
          ),
        const SizedBox(height: 22),
        Text(l.groupScanStep,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(l.groupScanStepExplain,
            style: const TextStyle(
                color: AppColors.muted, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        for (final r in all)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                key: Key('handover-device-${r.id}'),
                title: Text(r.titleFor(lang),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(_scanned[r.id] != null
                    ? l.groupScannedUnit(_scanned[r.id]!)
                    : l.unitCodeLabel(r.unitCode)),
                trailing: ready.contains(r)
                    ? (_scanned[r.id] != null
                        ? const Icon(Icons.check_circle_rounded,
                            color: AppColors.available)
                        : FilledButton.tonal(
                            key: Key('scan-${r.id}'),
                            onPressed:
                                _busy || !allPaid ? null : () => _scan(r),
                            child: Text(l.groupScanDevice)))
                    : ReservationStatusBadge(status: effectiveStatus(r, now)),
                onLongPress: ready.contains(r) && _scanned[r.id] != null
                    ? () => setState(() => _scanned.remove(r.id))
                    : null,
              ),
            ),
          ),
        const SizedBox(height: 14),
        PrimaryCtaButton(
          label: l.groupHandOverAll(ready.length),
          icon: Icons.inventory_2_outlined,
          busy: _busy,
          onPressed: allPaid && allScanned ? () => _handOver(ready) : null,
        ),
        if (ready.isNotEmpty && !allPaid)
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
