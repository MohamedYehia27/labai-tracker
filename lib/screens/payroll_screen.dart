import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app/services.dart';
import '../domain/jerusalem_time.dart';
import '../domain/shift_rules.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/shift.dart';
import '../models/staff_member.dart';
import '../theme/app_colors.dart';
import '../widgets/messages.dart';
import '../widgets/shift_widgets.dart';
import '../widgets/skeleton.dart';

/// Admin: hours and pay of every employee for a chosen month. A shift counts
/// in the month it started in. Open shifts are listed but not counted until
/// they are closed.
class PayrollScreen extends StatefulWidget {
  const PayrollScreen({super.key, required this.admin});

  final AppUser admin;

  @override
  State<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends State<PayrollScreen> {
  late int _year;
  late int _month;
  late Stream<List<Shift>> _shifts;
  final Stream<List<StaffMember>> _roster = Services.roster.watchAll();

  @override
  void initState() {
    super.initState();
    final now = JerusalemTime.now();
    _year = now.year;
    _month = now.month;
    _shifts = _watch();
  }

  Stream<List<Shift>> _watch() {
    final r = ShiftRules.monthRange(_year, _month);
    return Services.shifts.watchRange(r.from, r.to);
  }

  bool get _isCurrent {
    final now = JerusalemTime.now();
    return _year == now.year && _month == now.month;
  }

  void _move(int delta) {
    setState(() {
      final d = DateTime(_year, _month + delta);
      _year = d.year;
      _month = d.month;
      _shifts = _watch();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final title =
        DateFormat('MMMM y', context.lang).format(DateTime(_year, _month));
    return Scaffold(
      appBar: AppBar(title: Text(l.hoursAndPayroll)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  tooltip: l.previousMonth,
                  onPressed: () => _move(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(title,
                      key: const ValueKey('payroll-month'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                ),
                IconButton(
                  tooltip: l.nextMonth,
                  onPressed: _isCurrent ? null : () => _move(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<StaffMember>>(
              stream: _roster,
              builder: (context, rosterSnap) => StreamBuilder<List<Shift>>(
                stream: _shifts,
                builder: (context, snap) {
                  final error = snap.error ?? rosterSnap.error;
                  if (error != null) {
                    return EmptyState(
                        icon: Icons.cloud_off_outlined,
                        message: friendlyError(context, error));
                  }
                  if (!snap.hasData || !rosterSnap.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: SkeletonList(count: 4, itemHeight: 60),
                    );
                  }
                  final summary = ShiftRules.summarize(
                      snap.data!, rosterSnap.data!,
                      role: 'staff');
                  if (summary.rows.isEmpty) {
                    return EmptyState(
                        icon: Icons.timer_off_outlined,
                        message: l.noShiftsInMonth);
                  }
                  return _Table(
                    summary: summary,
                    onOpen: (row) => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => PayrollDetailScreen(
                                admin: widget.admin,
                                memberKey: row.key,
                                year: _year,
                                month: _month))),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Table extends StatelessWidget {
  const _Table({required this.summary, required this.onOpen});

  final PayrollSummary summary;
  final void Function(PayrollRow) onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final open = summary.rows.fold<int>(0, (s, r) => s + r.openCount);
    const bold = TextStyle(fontWeight: FontWeight.w800);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                showCheckboxColumn: false,
                columnSpacing: 20,
                columns: [
                  DataColumn(label: Text(l.colEmployee)),
                  DataColumn(label: Text(l.colShifts), numeric: true),
                  DataColumn(label: Text(l.colHours), numeric: true),
                  DataColumn(label: Text(l.colWage), numeric: true),
                  DataColumn(label: Text(l.colSalary), numeric: true),
                ],
                rows: [
                  for (final r in summary.rows)
                    DataRow(
                      onSelectChanged: (_) => onOpen(r),
                      cells: [
                        DataCell(Text(r.openCount > 0 ? '${r.name} ⏱' : r.name,
                            style: bold)),
                        DataCell(Text('${r.closedCount}')),
                        DataCell(Text(ShiftRules.formatHm(r.minutes))),
                        DataCell(Text(r.wage == null
                            ? '—'
                            : ShiftRules.formatAgorot(
                                (r.wage! * 100).round()))),
                        DataCell(Text(r.wage == null
                            ? '—'
                            : ShiftRules.formatAgorot(r.salaryAgorot))),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.tint)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                        child: Text(l.payrollTotal,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800))),
                    Text(ShiftRules.formatHm(summary.totalMinutes),
                        key: const ValueKey('payroll-total-hours'),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(width: 20),
                    Text(ShiftRules.formatAgorot(summary.totalSalaryAgorot),
                        key: const ValueKey('payroll-total-salary'),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                  ],
                ),
                if (open > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(l.openShiftsNote(open),
                        style: const TextStyle(
                            color: AppColors.lowStock,
                            fontWeight: FontWeight.w700,
                            fontSize: 12)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One employee's shifts in the month, with the admin's corrections.
class PayrollDetailScreen extends StatefulWidget {
  const PayrollDetailScreen({
    super.key,
    required this.admin,
    required this.memberKey,
    required this.year,
    required this.month,
  });

  final AppUser admin;
  final String memberKey;
  final int year;
  final int month;

  @override
  State<PayrollDetailScreen> createState() => _PayrollDetailScreenState();
}

class _PayrollDetailScreenState extends State<PayrollDetailScreen> {
  late final Stream<List<Shift>> _shifts = () {
    final r = ShiftRules.monthRange(widget.year, widget.month);
    return Services.shifts.watchRange(r.from, r.to);
  }();
  final Stream<List<StaffMember>> _roster = Services.roster.watchAll();

  Future<void> _correct(Shift shift) async {
    final l = context.l10n;
    final result = await showDialog<({DateTime start, DateTime end})>(
      context: context,
      builder: (context) => EditShiftDialog(shift: shift),
    );
    if (result == null || !mounted) return;
    try {
      await Services.shifts.correct(
          shift: shift,
          admin: widget.admin,
          startAt: result.start,
          endAt: result.end);
      if (mounted) showMessage(context, l.shiftCorrected);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.hoursAndPayroll)),
      body: StreamBuilder<List<StaffMember>>(
        stream: _roster,
        builder: (context, rosterSnap) => StreamBuilder<List<Shift>>(
          stream: _shifts,
          builder: (context, snap) {
            final error = snap.error ?? rosterSnap.error;
            if (error != null) {
              return EmptyState(
                  icon: Icons.cloud_off_outlined,
                  message: friendlyError(context, error));
            }
            if (!snap.hasData || !rosterSnap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: SkeletonList(count: 3, itemHeight: 70),
              );
            }
            final summary = ShiftRules.summarize(snap.data!, rosterSnap.data!,
                role: 'staff');
            final row = summary.rows
                .where((r) => r.key == widget.memberKey)
                .firstOrNull;
            if (row == null) {
              return EmptyState(
                  icon: Icons.timer_off_outlined, message: l.noShiftsInMonth);
            }
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(row.name,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                    '${l.hoursThisMonth(ShiftRules.formatHm(row.minutes))}'
                    '${row.wage == null ? '' : ' · ${ShiftRules.formatAgorot(row.salaryAgorot)}'}',
                    style: const TextStyle(
                        color: AppColors.muted, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                for (final s in row.shifts.reversed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ShiftTile(
                      shift: s,
                      trailing: IconButton(
                        tooltip:
                            s.isOpen ? l.closeShiftAction : l.editShiftTimes,
                        onPressed: () => _correct(s),
                        icon: Icon(s.isOpen
                            ? Icons.stop_circle_outlined
                            : Icons.edit_outlined),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Pick the start and the end of a shift (Jerusalem time). For an open shift
/// the end starts at "now"; saving closes it.
class EditShiftDialog extends StatefulWidget {
  const EditShiftDialog({super.key, required this.shift, this.now});

  final Shift shift;

  /// For tests.
  final DateTime? now;

  @override
  State<EditShiftDialog> createState() => _EditShiftDialogState();
}

class _EditShiftDialogState extends State<EditShiftDialog> {
  late DateTime _start = widget.shift.startAt;
  late DateTime _end = widget.shift.endAt ?? (widget.now ?? DateTime.now());

  DateTime get _now => widget.now ?? DateTime.now();

  bool get _valid => _end.isAfter(_start) && !_end.isAfter(_now);

  Future<DateTime?> _pick(DateTime instant) async {
    final wall = JerusalemTime.wallClock(instant);
    final day = await showDatePicker(
      context: context,
      initialDate: DateTime(wall.year, wall.month, wall.day),
      firstDate: DateTime(2020),
      lastDate: DateTime(_now.year + 1),
    );
    if (day == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: wall.hour, minute: wall.minute),
    );
    if (time == null) return null;
    return JerusalemTime.at(
            DateTime.utc(day.year, day.month, day.day), time.hour, time.minute)
        .toUtc();
  }

  String _label(DateTime instant) {
    final wall = JerusalemTime.wallClock(instant);
    return '${DateFormat('d MMM y', context.lang).format(wall)}  ${shiftClock(instant)}';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(widget.shift.isOpen ? l.closeShiftAction : l.editShiftTimes),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.shift.fullName,
              style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.shiftStartLabel),
            subtitle: Text(_label(_start)),
            trailing: const Icon(Icons.edit_calendar_outlined),
            onTap: () async {
              final v = await _pick(_start);
              if (v != null) setState(() => _start = v);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.shiftEndLabel),
            subtitle: Text(_label(_end)),
            trailing: const Icon(Icons.edit_calendar_outlined),
            onTap: () async {
              final v = await _pick(_end);
              if (v != null) setState(() => _end = v);
            },
          ),
          if (!_valid)
            Text(l.shiftEndBeforeStart,
                style: const TextStyle(
                    color: AppColors.unavailable,
                    fontWeight: FontWeight.w700,
                    fontSize: 12)),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.cancel)),
        FilledButton(
            onPressed: _valid
                ? () => Navigator.of(context).pop((start: _start, end: _end))
                : null,
            child: Text(l.saveAction)),
      ],
    );
  }
}
