import 'package:flutter/material.dart';

import '../../app/services.dart';
import '../../domain/format.dart';
import '../../domain/jerusalem_time.dart';
import '../../domain/reservation_rules.dart';
import '../../l10n/l10n.dart';
import '../../models/app_user.dart';
import '../../models/reservation.dart';
import '../../theme/app_colors.dart';
import '../../widgets/messages.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/status_badge.dart';
import '../scan_flow.dart';
import '../my_loans_screen.dart' show groupedByBasket;
import 'group_handover_screen.dart';
import 'group_return_screen.dart';
import 'handover_screen.dart';
import 'receive_return_screen.dart';

/// F5-1, F5-2, F5-7: the work tasks. Pickups (today first), active loans and
/// overdue loans, with the scan button for a student's reservation QR. It does
/// not scroll itself: the page around it does.
class StaffTasks extends StatefulWidget {
  const StaffTasks({super.key, required this.user});

  final AppUser user;

  @override
  State<StaffTasks> createState() => _StaffTasksState();
}

enum _Kind { pickups, active, overdue }

class _StaffTasksState extends State<StaffTasks> {
  late final Stream<List<Reservation>> _stream =
      Services.reservations.watchOpen();
  _Kind _kind = _Kind.pickups;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return StreamBuilder<List<Reservation>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return EmptyState(
              icon: Icons.cloud_off_outlined,
              message: friendlyError(context, snapshot.error!));
        }
        if (!snapshot.hasData) {
          return const SkeletonList(count: 3, itemHeight: 90);
        }
        final all = snapshot.data!;
        Services.reservations.expireStale(all);
        final now = JerusalemTime.now();
        final today = dayOf(now);
        final pickups = all
            .where((r) => r.isReserved && !r.isExpiredAt(now))
            .toList()
          ..sort((a, b) => a.startDate.compareTo(b.startDate));
        final active =
            all.where((r) => r.isActive && !r.isOverdueAt(now)).toList();
        final overdue = all.where((r) => r.isOverdueAt(now)).toList();
        final (items, empty) = switch (_kind) {
          _Kind.pickups => (pickups, l.noPickups),
          _Kind.active => (active, l.noActiveLoans),
          _Kind.overdue => (overdue, l.noOverdue),
        };
        Widget chip(_Kind kind, String label) => ChoiceChip(
              label: Text(label),
              selected: _kind == kind,
              onSelected: (_) => setState(() => _kind = kind),
            );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: AppColors.terracotta),
                onPressed: () => openScanFlow(context, widget.user),
                icon: const Icon(Icons.qr_code_scanner),
                label: Text(l.scanReservationQr),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                chip(_Kind.pickups, l.tabPickups(pickups.length)),
                chip(_Kind.active, l.tabActive(active.length)),
                chip(_Kind.overdue, l.tabOverdue(overdue.length)),
              ],
            ),
            const SizedBox(height: 10),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(empty,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: AppColors.muted, fontWeight: FontWeight.w600)),
              )
            else
              for (final c in groupedByBasket(items))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: c.length > 1
                      ? _GroupCard(group: c, user: widget.user, today: today)
                      : _Card(
                          reservation: c.first, user: widget.user, today: today),
                ),
          ],
        );
      },
    );
  }
}

/// The admin's page for pickups and returns, opened from the Admin tab.
class StaffTasksScreen extends StatelessWidget {
  const StaffTasksScreen({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.l10n.pickupsAndReturns)),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [StaffTasks(user: user)],
        ),
      );
}

/// F10: the devices of one basket as ONE card (the list clusters them).
/// Waiting for pickup it opens the group handover; out on loan it opens the
/// list of the devices to receive back.
class _GroupCard extends StatelessWidget {
  const _GroupCard(
      {required this.group, required this.user, required this.today});

  final List<Reservation> group;
  final AppUser user;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final now = JerusalemTime.now();
    final first = group.first;
    final reserved = group.where((r) => r.isReserved).toList();
    final overdue = group.any((r) => r.isOverdueAt(now));
    final pickupToday = reserved.any((r) => r.startDate == today);
    final due = reserved
        .where((r) => !r.payment.readyForHandover)
        .fold<int>(0, (s, r) => s + r.payment.dueAtHandover);
    return Card(
      child: InkWell(
        key: Key('group-task-${first.groupId}'),
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => reserved.isNotEmpty
              ? GroupHandoverScreen(user: user, groupId: first.groupId!)
              : GroupReturnScreen(user: user, groupId: first.groupId!),
        )),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.shopping_basket_outlined,
                      size: 20, color: AppColors.teal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                        '${l.groupBadge(group.length)} · ${first.userName}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15)),
                  ),
                  if (overdue)
                    StatusBadge(label: l.overdue, color: AppColors.unavailable)
                  else if (pickupToday)
                    StatusBadge(
                        label: l.pickupToday,
                        color: AppColors.terracotta,
                        filled: true,
                        foreground: Colors.white),
                ],
              ),
              const SizedBox(height: 4),
              Text(group.map((r) => r.titleFor(lang)).join(' · '),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: AppColors.muted)),
              Text(
                  reserved.isNotEmpty
                      ? l.bookingRange(formatDay(first.startDate, lang),
                          formatDay(first.endDate, lang), first.days)
                      : l.returnAtOfficeBy(formatDayYear(first.endDate, lang)),
                  style: const TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                      fontSize: 12)),
              if (due > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(l.paymentPending(formatMoney(due)),
                      style: const TextStyle(
                          color: AppColors.lowStock,
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card(
      {required this.reservation, required this.user, required this.today});

  final Reservation reservation;
  final AppUser user;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final l = context.l10n;
    final lang = context.lang;
    final now = JerusalemTime.now();
    final overdue = r.isOverdueAt(now);
    final pickupToday = r.isReserved && r.startDate == today;
    final next = r.payment.nextUnpaid;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => r.isReserved && r.groupId != null
              ? GroupHandoverScreen(user: user, groupId: r.groupId!)
              : r.isReserved
                  ? HandoverScreen(user: user, reservationId: r.id)
                  : ReceiveReturnScreen(user: user, reservationId: r.id),
        )),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('${r.titleFor(lang)} · ${r.unitCode}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15)),
                  ),
                  if (overdue)
                    StatusBadge(label: l.overdue, color: AppColors.unavailable)
                  else if (pickupToday)
                    StatusBadge(
                        label: l.pickupToday,
                        color: AppColors.terracotta,
                        filled: true,
                        foreground: Colors.white),
                ],
              ),
              const SizedBox(height: 4),
              Text(r.userName,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: AppColors.muted)),
              Text(
                  r.isReserved
                      ? l.bookingRange(formatDay(r.startDate, lang),
                          formatDay(r.endDate, lang), r.days)
                      : l.returnAtOfficeBy(formatDayYear(r.endDate, lang)),
                  style: const TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                      fontSize: 12)),
              if (r.isReserved && !r.payment.readyForHandover)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                      l.paymentPending(formatMoney(r.payment.dueAtHandover)),
                      style: const TextStyle(
                          color: AppColors.lowStock,
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                ),
              if (r.isActive && next != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () async {
                      try {
                        await Services.reservations.recordPayment(
                            reservationId: r.id,
                            staffUid: user.uid,
                            installments: [next.number]);
                        if (context.mounted) {
                          showMessage(context, l.paymentRecorded);
                        }
                      } catch (e) {
                        if (context.mounted) {
                          showMessage(context, friendlyError(context, e),
                              error: true);
                        }
                      }
                    },
                    icon: const Icon(Icons.payments_outlined, size: 18),
                    label: Text(l.recordInstallment(
                        next.number, formatMoney(next.amount))),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
