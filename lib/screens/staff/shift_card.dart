import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/services.dart';
import '../../domain/jerusalem_time.dart';
import '../../domain/shift_rules.dart';
import '../../l10n/l10n.dart';
import '../../models/app_user.dart';
import '../../models/shift.dart';
import '../../theme/app_colors.dart';
import '../../widgets/messages.dart';
import '../../widgets/shift_widgets.dart';
import '../../widgets/skeleton.dart';

/// Start / end shift, with the running time while a shift is open.
class ShiftCard extends StatefulWidget {
  const ShiftCard({super.key, required this.user});

  final AppUser user;

  @override
  State<ShiftCard> createState() => _ShiftCardState();
}

class _ShiftCardState extends State<ShiftCard> {
  late final Stream<List<Shift>> _stream =
      Services.shifts.watchMine(widget.user.uid);
  Timer? _tick;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final code = await Services.auth.ownStaffCode(widget.user.uid);
      if (code == null) throw StateError('no login code');
      await Services.shifts.start(widget.user, code);
      if (mounted) showMessage(context, l.shiftStarted);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
    setState(() => _busy = true);
    try {
      await Services.shifts.end(shift);
      if (mounted) showMessage(context, l.shiftEnded);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return StreamBuilder<List<Shift>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const SizedBox.shrink();
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: SkeletonList(count: 1, itemHeight: 74),
          );
        }
        final open = snapshot.data!.where((s) => s.isOpen).firstOrNull;
        final running = open == null
            ? null
            : ShiftRules.formatHm(
                ShiftRules.minutes(open.startAt, DateTime.now()));
        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(Icons.timer_outlined,
                      color:
                          open == null ? AppColors.muted : AppColors.terracotta,
                      size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.shiftCardTitle,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 16)),
                        Text(
                            open == null
                                ? l.shiftNone
                                : '${l.shiftRunning(running!)}'
                                    ' · ${shiftClock(open.startAt)}',
                            style: const TextStyle(
                                color: AppColors.muted,
                                fontWeight: FontWeight.w600,
                                fontSize: 13)),
                      ],
                    ),
                  ),
                  FilledButton(
                    key: const ValueKey('shift-button'),
                    style: FilledButton.styleFrom(
                        backgroundColor: open == null
                            ? AppColors.available
                            : AppColors.terracotta),
                    onPressed: _busy
                        ? null
                        : (open == null ? _start : () => _end(open)),
                    child: Text(open == null ? l.startShift : l.endShift),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// "My hours": this month's shifts and their total. No wage, no salary.
class MyHoursTab extends StatefulWidget {
  const MyHoursTab({super.key, required this.user});

  final AppUser user;

  @override
  State<MyHoursTab> createState() => _MyHoursTabState();
}

class _MyHoursTabState extends State<MyHoursTab> {
  late final Stream<List<Shift>> _stream =
      Services.shifts.watchMine(widget.user.uid);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return StreamBuilder<List<Shift>>(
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
            child: SkeletonList(count: 3, itemHeight: 70),
          );
        }
        final now = JerusalemTime.now();
        final mine = snapshot.data!
            .where((s) => ShiftRules.inMonth(s.startAt, now.year, now.month))
            .toList();
        if (mine.isEmpty) {
          return EmptyState(
              icon: Icons.timer_off_outlined, message: l.noShiftsThisMonth);
        }
        final total = ShiftRules.formatHm(ShiftRules.closedMinutes(mine));
        return ListView.separated(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 130),
          itemCount: mine.length + 1,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, i) => i == 0
              ? Text(l.hoursThisMonth(total),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 18))
              : ShiftTile(shift: mine[i - 1]),
        );
      },
    );
  }
}
