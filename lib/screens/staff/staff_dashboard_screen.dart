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
import 'handover_screen.dart';
import 'shift_card.dart';
import 'receive_return_screen.dart';

/// F5-1, F5-2, F5-7: staff tab. Pickups (today first), active loans and
/// overdue loans, with the scan button for a student's reservation QR.
class StaffDashboardScreen extends StatefulWidget {
  const StaffDashboardScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<StaffDashboardScreen> createState() => _StaffDashboardScreenState();
}

class _StaffDashboardScreenState extends State<StaffDashboardScreen> {
  late final Stream<List<Reservation>> _stream =
      Services.reservations.watchOpen();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      bottom: false,
      child: StreamBuilder<List<Reservation>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
                icon: Icons.cloud_off_outlined,
                message: friendlyError(context, snapshot.error!));
          }
          if (!snapshot.hasData) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: SkeletonList(count: 4, itemHeight: 90),
            );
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
          return DefaultTabController(
            length: widget.user.isAdmin ? 3 : 4,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(l.navStaff,
                            style: const TextStyle(
                                fontSize: 26, fontWeight: FontWeight.w800)),
                      ),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                            backgroundColor: AppColors.terracotta),
                        onPressed: () => openScanFlow(context, widget.user),
                        icon: const Icon(Icons.qr_code_scanner),
                        label: Text(l.scanReservationQr),
                      ),
                    ],
                  ),
                ),
                if (!widget.user.isAdmin) ShiftCard(user: widget.user),
                TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: [
                    Tab(text: l.tabPickups(pickups.length)),
                    Tab(text: l.tabActive(active.length)),
                    Tab(text: l.tabOverdue(overdue.length)),
                    if (!widget.user.isAdmin) Tab(text: l.myHours),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _list(context, pickups, l.noPickups, today),
                      _list(context, active, l.noActiveLoans, today),
                      _list(context, overdue, l.noOverdue, today),
                      if (!widget.user.isAdmin) MyHoursTab(user: widget.user),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _list(BuildContext context, List<Reservation> items, String empty,
      DateTime today) {
    if (items.isEmpty) {
      return EmptyState(icon: Icons.inbox_outlined, message: empty);
    }
    return ListView.separated(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 130),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) =>
          _Card(reservation: items[i], user: widget.user, today: today),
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
          builder: (_) => r.isReserved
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
