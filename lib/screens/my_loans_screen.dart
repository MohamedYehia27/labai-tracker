import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../domain/jerusalem_time.dart';
import '../domain/loan_rules.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/enums.dart';
import '../models/reservation.dart';
import '../theme/app_colors.dart';
import '../widgets/messages.dart';
import '../widgets/reservation_widgets.dart';
import '../widgets/skeleton.dart';
import '../widgets/stat_chip.dart';
import '../widgets/status_badge.dart';
import 'damage_report_screen.dart';
import 'group_confirm_screen.dart';
import 'reservation_confirm_screen.dart';

/// My bookings (FR-8, F4, F6): active loans (overdue flagged), reserved
/// pickups with their QR, and history.
class MyLoansScreen extends StatefulWidget {
  const MyLoansScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<MyLoansScreen> createState() => _MyLoansScreenState();
}

class _MyLoansScreenState extends State<MyLoansScreen> {
  late final Stream<List<Reservation>> _stream =
      Services.reservations.watchMine(widget.user.uid);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: StreamBuilder<List<Reservation>>(
        stream: _stream,
        builder: (context, snapshot) {
          final Widget body;
          if (snapshot.hasError) {
            body = EmptyState(
                icon: Icons.cloud_off_outlined,
                message: friendlyError(context, snapshot.error!));
          } else if (!snapshot.hasData) {
            body = const Padding(
              padding: EdgeInsetsDirectional.fromSTEB(20, 16, 20, 0),
              child: SkeletonList(count: 4, itemHeight: 120),
            );
          } else {
            body = _content(context, snapshot.data!);
          }
          return ListView(
            padding: const EdgeInsetsDirectional.only(bottom: 130),
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 0),
                child: Text(context.l10n.navMyLoans,
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w800)),
              ),
              body,
            ],
          );
        },
      ),
    );
  }

  Widget _content(BuildContext context, List<Reservation> all) {
    final l = context.l10n;
    final now = JerusalemTime.now();
    final active = all.where((r) => r.isActive).toList();
    final reserved = all
        .where((r) => effectiveStatus(r, now) == ReservationStatus.reserved)
        .toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    final history = all
        .where((r) =>
            !r.isActive &&
            effectiveStatus(r, now) != ReservationStatus.reserved)
        .toList();
    final onTime = history
        .where((r) => r.status == ReservationStatus.returned && r.lateDays == 0)
        .length;

    if (all.isEmpty) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(top: 60),
        child:
            EmptyState(icon: Icons.assignment_outlined, message: l.noLoansYet),
      );
    }
    final overdueCount = active.where((r) => r.isOverdueAt(now)).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                  child: StatChip(
                      value: '${active.length}',
                      label: l.statActive,
                      onDark: false)),
              const SizedBox(width: 10),
              Expanded(
                  child: StatChip(
                      value: '${reserved.length}',
                      label: l.statReadyPickup,
                      onDark: false)),
              const SizedBox(width: 10),
              Expanded(
                  child: StatChip(
                      value: '$onTime',
                      label: l.statReturnedOnTime,
                      lime: true)),
            ],
          ),
          if (overdueCount > 0) ...[
            const SizedBox(height: 16),
            InfoBanner(
                icon: Icons.warning_amber_rounded, text: l.overdueBlocksNote),
          ],
          const SizedBox(height: 24),
          _Heading(l.activeLoansHeading(active.length)),
          if (active.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l.noActiveLoans,
                  style: const TextStyle(color: AppColors.muted)),
            ),
          for (final c in groupedByBasket(active))
            _clustered(
              c,
              (r) => _ActiveCard(reservation: r, user: widget.user, now: now),
            ),
          if (reserved.isNotEmpty) ...[
            const SizedBox(height: 24),
            _Heading(l.reservedHeading(reserved.length)),
            for (final c in groupedByBasket(reserved))
              if (c.length > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _ReservedGroupCard(group: c, user: widget.user),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _ReservedCard(reservation: c.first, user: widget.user),
                ),
          ],
          const SizedBox(height: 24),
          _Heading(l.historyHeading(history.length)),
          for (final c in groupedByBasket(history))
            _clustered(
              c,
              (r) => _HistoryRow(reservation: r, now: now, user: widget.user),
            ),
        ],
      ),
    );
  }

  /// One reservation as is; the devices of one basket together in a box.
  Widget _clustered(
      List<Reservation> cluster, Widget Function(Reservation) card) {
    if (cluster.length == 1) {
      return Padding(
          padding: const EdgeInsets.only(top: 12), child: card(cluster.first));
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: _GroupBox(
        key: Key('group-box-${cluster.first.groupId}'),
        user: widget.user,
        group: cluster,
        children: [
          for (final r in cluster)
            Padding(padding: const EdgeInsets.only(top: 8), child: card(r)),
        ],
      ),
    );
  }
}

/// F10: reservations that belong to one basket are shown together. The list
/// keeps its order; a basket appears where its first member was. Bookings
/// without a group stay alone.
List<List<Reservation>> groupedByBasket(List<Reservation> list) {
  final result = <List<Reservation>>[];
  final byGroup = <String, List<Reservation>>{};
  for (final r in list) {
    final g = r.groupId;
    if (g == null) {
      result.add([r]);
    } else if (byGroup.containsKey(g)) {
      byGroup[g]!.add(r);
    } else {
      final cluster = [r];
      byGroup[g] = cluster;
      result.add(cluster);
    }
  }
  return result;
}

void _openGroup(BuildContext context, AppUser user, String groupId) =>
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => GroupConfirmScreen(user: user, groupId: groupId),
    ));

class _GroupBox extends StatelessWidget {
  const _GroupBox(
      {super.key,
      required this.user,
      required this.group,
      required this.children});

  final AppUser user;
  final List<Reservation> group;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => _openGroup(context, user, group.first.groupId!),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  const Icon(Icons.shopping_basket_outlined,
                      size: 18, color: AppColors.teal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(l.groupBadge(group.length),
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 13)),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 20),
                ],
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

/// A basket still waiting for pickup: one card with the group QR.
class _ReservedGroupCard extends StatelessWidget {
  const _ReservedGroupCard({required this.group, required this.user});

  final List<Reservation> group;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final first = group.first;
    return InkWell(
      key: Key('group-card-${first.groupId}'),
      borderRadius: BorderRadius.circular(20),
      onTap: () => _openGroup(context, user, first.groupId!),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.sand,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Icon(Icons.qr_code_2_rounded, color: AppColors.ink, size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.groupBadge(group.length),
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15)),
                  Text(group.map((r) => r.titleFor(lang)).join(' · '),
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 12)),
                  Text(
                      l.bookingRange(formatDay(first.startDate, lang),
                          formatDay(first.endDate, lang), first.days),
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 12)),
                  Text(l.tapToShowQr,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800));
}

void _openQr(BuildContext context, AppUser user, Reservation r) =>
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ReservationConfirmScreen(user: user, reservationId: r.id),
    ));

class _ActiveCard extends StatelessWidget {
  const _ActiveCard(
      {required this.reservation, required this.user, required this.now});

  final Reservation reservation;
  final AppUser user;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final l = context.l10n;
    final lang = context.lang;
    final overdue = r.isOverdueAt(now);
    final daysLeft =
        r.endDate.difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    final handedOver = r.handedOverAt;
    final canReport = handedOver != null &&
        LoanRules.canReportDamage(handedOver, DateTime.now());
    final total = r.days;
    final used = (total - daysLeft - 1).clamp(0, total) / total;

    final badge = overdue
        ? StatusBadge(label: l.overdue, color: AppColors.unavailable)
        : daysLeft == 0
            ? StatusBadge(
                label: l.dueToday,
                color: AppColors.terracotta,
                filled: true,
                foreground: Colors.white)
            : StatusBadge(
                label: l.timeLeft(l.daysCount(daysLeft)),
                color: AppColors.sand,
                filled: true);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.titleFor(lang),
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(l.unitCodeLabel(r.unitCode),
                          style: const TextStyle(
                              color: AppColors.muted,
                              fontWeight: FontWeight.w600,
                              fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                badge,
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: overdue ? 1 : used.toDouble(),
                minHeight: 8,
                color: overdue ? AppColors.unavailable : AppColors.teal,
                backgroundColor: AppColors.tint,
              ),
            ),
            const SizedBox(height: 8),
            Text(
                overdue
                    ? l.overdueDaysNote(ReservationLate.days(r, now),
                        formatDayYear(r.endDate, lang))
                    : l.returnAtOfficeBy(formatDayYear(r.endDate, lang)),
                style: TextStyle(
                    color: overdue ? AppColors.unavailable : AppColors.muted,
                    fontWeight: FontWeight.w700,
                    fontSize: 12)),
            const SizedBox(height: 12),
            if (canReport)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => DamageReportScreen(reservation: r),
                  )),
                  icon:
                      const Icon(Icons.report_gmailerrorred_outlined, size: 20),
                  label: Text(l.reportDamageAction),
                ),
              )
            else
              Text(l.reportWindowClosedNote,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

/// Late days of an overdue loan, for the card text.
class ReservationLate {
  static int days(Reservation r, DateTime now) =>
      DateTime.utc(now.year, now.month, now.day).difference(r.endDate).inDays;
}

class _ReservedCard extends StatelessWidget {
  const _ReservedCard({required this.reservation, required this.user});

  final Reservation reservation;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final l = context.l10n;
    final lang = context.lang;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _openQr(context, user, r),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.sand,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Icon(Icons.qr_code_2_rounded, color: AppColors.ink, size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.titleFor(lang),
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15)),
                  Text(
                      l.bookingRange(formatDay(r.startDate, lang),
                          formatDay(r.endDate, lang), r.days),
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 12)),
                  Text(l.tapToShowQr,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow(
      {required this.reservation, required this.now, required this.user});

  final Reservation reservation;
  final DateTime now;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final l = context.l10n;
    final lang = context.lang;
    final status = effectiveStatus(r, now);
    final refund = r.payment.depositRefund;
    final lines = [
      l.bookingRange(
          formatDay(r.startDate, lang), formatDay(r.endDate, lang), r.days),
      if (r.lateDays > 0) l.lateDaysNote(r.lateDays),
      if (refund != null) l.depositRefundedNote(formatMoney(refund)),
      if (r.missingComponents.isNotEmpty)
        l.missingList(r.missingComponents.join(', ')),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.tint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                  status == ReservationStatus.returned
                      ? Icons.check_rounded
                      : Icons.event_busy_outlined,
                  color: AppColors.onTint),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${r.titleFor(lang)} · ${r.unitCode}',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(lines.join('\n'),
                      style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          height: 1.35)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ReservationStatusBadge(status: status),
          ],
        ),
      ),
    );
  }
}
