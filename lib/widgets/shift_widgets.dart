import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../domain/format.dart';
import '../domain/jerusalem_time.dart';
import '../domain/shift_rules.dart';
import '../l10n/l10n.dart';
import '../models/shift.dart';
import '../theme/app_colors.dart';

/// "08:05" in Jerusalem time for a moment.
String shiftClock(DateTime moment) =>
    DateFormat('HH:mm', 'en').format(JerusalemTime.wallClock(moment));

/// One shift as a list tile: day, times, duration, and correction note.
class ShiftTile extends StatelessWidget {
  const ShiftTile({super.key, required this.shift, this.trailing, this.now});

  final Shift shift;
  final Widget? trailing;

  /// For tests; defaults to the current time.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final s = shift;
    final day = formatDayYear(JerusalemTime.wallClock(s.startAt), lang);
    final range = s.isOpen
        ? '${shiftClock(s.startAt)} – …'
        : '${shiftClock(s.startAt)} – ${shiftClock(s.endAt!)}';
    final until = now ?? DateTime.now();
    final minutes = ShiftRules.worked(s, until).inMinutes;
    final rest = ShiftRules.breakTime(s, until).inMinutes;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(day,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15)),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(range,
                        style: const TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w700)),
                  ),
                  if (rest > 0)
                    Text(l.breakDuration(ShiftRules.formatHm(rest)),
                        style: const TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w600,
                            fontSize: 12)),
                  if (s.wasEdited)
                    Text(
                        l.shiftCorrectedBy(
                            (s.editedByName ?? '').trim().isEmpty
                                ? '—'
                                : s.editedByName!),
                        style: const TextStyle(
                            color: AppColors.lowStock,
                            fontWeight: FontWeight.w600,
                            fontSize: 12)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                    s.isOpen
                        ? l.shiftInProgress
                        : l.shiftHours(ShiftRules.formatHm(minutes)),
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color:
                            s.isOpen ? AppColors.terracotta : AppColors.ink)),
              ],
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
