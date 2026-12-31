import 'package:flutter/material.dart';

import '../../app/services.dart';
import '../../domain/jerusalem_time.dart';
import '../../domain/shift_rules.dart';
import '../../l10n/l10n.dart';
import '../../models/app_user.dart';
import '../../models/shift.dart';
import '../../theme/app_colors.dart';
import '../../widgets/chat_button.dart';
import '../../widgets/messages.dart';
import '../../widgets/shift_widgets.dart';
import '../../widgets/skeleton.dart';
import 'shift_card.dart';
import 'staff_tasks.dart';

/// The staff tab "My shift": the shift controls, this month's hours, the work
/// tasks and this month's shifts. Only the person's own hours, never a wage.
class MyShiftScreen extends StatefulWidget {
  const MyShiftScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<MyShiftScreen> createState() => _MyShiftScreenState();
}

class _MyShiftScreenState extends State<MyShiftScreen> {
  late final Stream<List<Shift>> _stream =
      Services.shifts.watchMine(widget.user.uid);
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, String done) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) showMessage(context, done);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _start() => _run(() async {
        final code = await Services.auth.ownStaffCode(widget.user.uid);
        if (code == null) throw StateError('no login code');
        await Services.shifts.start(widget.user, code);
      }, context.l10n.shiftStarted);

  Future<void> _end(Shift shift) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.endShiftTitle),
        content: Text(l.endShiftBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.cancel)),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l.endShift)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _run(() => Services.shifts.end(shift), l.shiftEnded);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const heading = TextStyle(fontSize: 20, fontWeight: FontWeight.w800);
    return SafeArea(
      bottom: false,
      child: StreamBuilder<List<Shift>>(
        stream: _stream,
        builder: (context, snapshot) {
          final shifts = snapshot.data;
          final now = JerusalemTime.now();
          final month = (shifts ?? const <Shift>[])
              .where((s) => ShiftRules.inMonth(s.startAt, now.year, now.month))
              .toList();
          return ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 130),
            children: [
              Text(l.navMyShift,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              if (snapshot.hasError)
                EmptyState(
                    icon: Icons.cloud_off_outlined,
                    message: friendlyError(context, snapshot.error!))
              else if (shifts == null)
                const SkeletonList(count: 1, itemHeight: 150)
              else ...[
                ShiftCard(
                  open: shifts.where((s) => s.isOpen).firstOrNull,
                  busy: _busy,
                  onStart: _start,
                  onBreak: (s) => _run(
                      () => Services.shifts.startBreak(s), l.breakStarted),
                  onResume: (s) =>
                      _run(() => Services.shifts.endBreak(s), l.breakEnded),
                  onEnd: _end,
                ),
                const SizedBox(height: 12),
                MonthSummary(shifts: month),
              ],
              const SizedBox(height: 24),
              InboxEntry(user: widget.user),
              const SizedBox(height: 16),
              Text(l.workTasks, style: heading),
              const SizedBox(height: 8),
              StaffTasks(user: widget.user),
              const SizedBox(height: 24),
              Text(l.myShiftsThisMonth, style: heading),
              const SizedBox(height: 8),
              if (shifts != null && month.isEmpty)
                Text(l.noShiftsThisMonth,
                    style: const TextStyle(color: AppColors.muted)),
              for (final s in month)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ShiftTile(shift: s),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// "Hours this month: 12:30" and the number of shifts. Closed shifts only,
/// like the payroll.
class MonthSummary extends StatelessWidget {
  const MonthSummary({super.key, required this.shifts});

  /// The person's shifts of this month.
  final List<Shift> shifts;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final total = ShiftRules.formatHm(ShiftRules.closedMinutes(shifts));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.hoursThisMonth(total),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        Text(l.shiftsCount(shifts.where((s) => !s.isOpen).length),
            style: const TextStyle(
                color: AppColors.muted, fontWeight: FontWeight.w700)),
      ],
    );
  }
}
