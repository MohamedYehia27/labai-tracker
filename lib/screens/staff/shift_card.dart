import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/shift_rules.dart';
import '../../l10n/l10n.dart';
import '../../models/shift.dart';
import '../../theme/app_colors.dart';
import '../../widgets/shift_widgets.dart';

/// The shift controls: status, a live counter of the working time, and the
/// start, break / resume and end buttons.
class ShiftCard extends StatefulWidget {
  const ShiftCard({
    super.key,
    required this.open,
    required this.busy,
    required this.onStart,
    required this.onBreak,
    required this.onResume,
    required this.onEnd,
    this.now,
  });

  /// The running shift, or null.
  final Shift? open;
  final bool busy;
  final VoidCallback onStart;
  final void Function(Shift) onBreak;
  final void Function(Shift) onResume;
  final void Function(Shift) onEnd;

  /// For tests.
  final DateTime Function()? now;

  @override
  State<ShiftCard> createState() => _ShiftCardState();
}

class _ShiftCardState extends State<ShiftCard> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.open != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final open = widget.open;
    final paused = open != null && open.onBreak;
    final color = open == null
        ? AppColors.muted
        : paused
            ? AppColors.lowStock
            : AppColors.available;
    final now = (widget.now ?? DateTime.now)();
    final rest = open == null
        ? 0
        : ShiftRules.breakTime(open, now).inMinutes;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                    paused
                        ? Icons.pause_circle_outline_rounded
                        : Icons.timer_outlined,
                    color: color,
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
                              : '${paused ? l.statusOnBreak : l.statusWorking}'
                                  ' · ${shiftClock(open.startAt)}',
                          style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w700,
                              fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            if (open != null) ...[
              const SizedBox(height: 10),
              Text(
                ShiftRules.formatHms(ShiftRules.worked(open, now)),
                key: const ValueKey('shift-counter'),
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 36, fontWeight: FontWeight.w800, color: color),
              ),
              if (rest > 0)
                Text(l.breakDuration(ShiftRules.formatHm(rest)),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: AppColors.muted, fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 12),
            if (open == null)
              FilledButton.icon(
                key: const ValueKey('shift-start'),
                style: FilledButton.styleFrom(
                    backgroundColor: AppColors.available),
                onPressed: widget.busy ? null : widget.onStart,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(l.startShift),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('shift-break'),
                      onPressed: widget.busy
                          ? null
                          : () => paused
                              ? widget.onResume(open)
                              : widget.onBreak(open),
                      icon: Icon(paused
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded),
                      label: Text(paused ? l.resumeShift : l.takeBreak),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      key: const ValueKey('shift-end'),
                      style: FilledButton.styleFrom(
                          backgroundColor: AppColors.terracotta),
                      onPressed:
                          widget.busy ? null : () => widget.onEnd(open),
                      icon: const Icon(Icons.stop_rounded),
                      label: Text(l.endShift),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
