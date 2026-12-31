import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/staff_member.dart';
import '../theme/app_colors.dart';
import '../widgets/chat_button.dart';
import '../widgets/messages.dart';
import '../widgets/skeleton.dart';
import '../widgets/status_badge.dart';
import 'payroll_screen.dart';
import 'staff/staff_tasks.dart';

/// Admin tab: the staff list and its management, hours and payroll, and the
/// pickups and returns. Codes are shown once, in a
/// dialog, when they are created; they are never stored in the app.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late final Stream<List<StaffMember>> _stream = Services.roster.watchAll();

  /// The admin's own login code, read from their private document.
  late final Future<String?> _ownCode =
      Services.auth.ownStaffCode(widget.user.uid);

  Future<void> _showCode(String name, String code) => showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          final l = context.l10n;
          return AlertDialog(
            title: Text(l.codeForTitle(name)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: SelectableText(code,
                      style: const TextStyle(
                          fontSize: 38,
                          letterSpacing: 6,
                          fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 10),
                Text(l.codeShownOnce,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: AppColors.unavailable,
                        fontWeight: FontWeight.w700)),
              ],
            ),
            actions: [
              TextButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: code));
                  if (context.mounted) showMessage(context, l.codeCopied);
                },
                icon: const Icon(Icons.copy_rounded),
                label: Text(l.copyCode),
              ),
              FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l.close)),
            ],
          );
        },
      );

  Future<void> _add() async {
    final result = await showDialog<({String name, String role, double? wage})>(
      context: context,
      builder: (context) => const AddStaffDialog(),
    );
    if (result == null || !mounted) return;
    final fullName = result.name;
    final role = result.role;
    try {
      final code = await Services.roster.add(
          fullName: fullName,
          role: role,
          adminUid: widget.user.uid,
          hourlyWage: result.wage);
      if (mounted) await _showCode(fullName, code);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    }
  }

  Future<void> _editWage(StaffMember m) async {
    final l = context.l10n;
    final wage = await showDialog<double>(
      context: context,
      builder: (context) => EditWageDialog(initial: m.hourlyWage),
    );
    if (wage == null || !mounted) return;
    try {
      await Services.roster.setHourlyWage(m.code, wage);
      if (mounted) showMessage(context, l.wageSaved);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    }
  }

  /// Removes the person (all their codes) after a confirmation.
  Future<void> _remove(StaffMember m, List<StaffMember> all) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.removeStaffTitle),
        content: Text(l.removeStaffBody(m.fullName)),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.cancel)),
          FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: AppColors.unavailable),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l.removeStaffAction)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await Services.roster.remove(
          entries: all.where((e) => e.memberId == m.memberId),
          admin: widget.user);
      if (mounted) showMessage(context, l.staffRemoved(m.fullName));
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    }
  }

  Future<void> _regenerate(StaffMember m) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.newCodeTitle),
        content: Text(l.newCodeBody(m.fullName)),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.cancel)),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l.newCodeAction)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      final code = await Services.roster
          .regenerate(member: m, adminUid: widget.user.uid);
      if (mounted) await _showCode(m.fullName, code);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(l.navAdmin,
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w800)),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: AppColors.terracotta),
                  onPressed: _add,
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: Text(l.addStaffAction),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 0),
            child: InboxEntry(user: widget.user),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) =>
                                PayrollScreen(admin: widget.user))),
                    icon: const Icon(Icons.schedule_rounded),
                    label: Text(l.hoursAndPayroll),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) =>
                                StaffTasksScreen(user: widget.user))),
                    icon: const Icon(Icons.assignment_turned_in_outlined),
                    label: Text(l.pickupsAndReturns),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<StaffMember>>(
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
                final everyone = snapshot.data!;
                // Removed people are gone from the list; the payroll still
                // knows them.
                final members = everyone.where((m) => !m.removed).toList();
                if (members.isEmpty) {
                  return EmptyState(
                      icon: Icons.groups_outlined, message: l.noStaffYet);
                }
                return FutureBuilder<String?>(
                  future: _ownCode,
                  builder: (context, own) => ListView.separated(
                    padding:
                        const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 130),
                    itemCount: members.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final m = members[i];
                      final self = m.code == own.data ||
                          everyone.any((e) =>
                              e.code == own.data && e.memberId == m.memberId);
                      return _MemberCard(
                        member: m,
                        self: self,
                        onRemove: self ? null : () => _remove(m, everyone),
                        onRegenerate: self ? null : () => _regenerate(m),
                        onWage: () => _editWage(m),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.member,
    required this.self,
    required this.onRemove,
    required this.onRegenerate,
    required this.onWage,
  });

  final StaffMember member;
  final bool self;
  final VoidCallback? onRemove;
  final VoidCallback? onRegenerate;
  final VoidCallback onWage;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final m = member;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(self ? '${m.fullName} (${l.you})' : m.fullName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16)),
                ),
                StatusBadge(
                    label: m.active ? l.memberActive : l.memberDisabled,
                    color:
                        m.active ? AppColors.available : AppColors.unavailable),
              ],
            ),
            const SizedBox(height: 4),
            Text(
                '${m.isAdmin ? l.roleAdmin : l.roleStaff}'
                '${m.createdAt == null ? '' : ' · ${l.addedOn(formatDayYear(m.createdAt!, lang))}'}',
                style: const TextStyle(
                    color: AppColors.muted, fontWeight: FontWeight.w600)),
            Text(
                m.hourlyWage == null
                    ? l.hourlyWageNotSet
                    : l.hourlyWageValue(_wageText(m.hourlyWage!)),
                style: const TextStyle(
                    color: AppColors.muted, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            if (self)
              Text(l.cannotDisableSelf,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: onWage,
                  icon: const Icon(Icons.payments_outlined),
                  label: Text(l.editWageAction),
                ),
                if (!self) ...[
                  TextButton.icon(
                    onPressed: onRegenerate,
                    icon: const Icon(Icons.vpn_key_outlined),
                    label: Text(l.newCodeAction),
                  ),
                  TextButton.icon(
                    key: const ValueKey('remove-staff'),
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.unavailable),
                    onPressed: onRemove,
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: Text(l.removeStaffAction),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "49" for 49.0, "42.5" for 42.5.
String _wageText(double w) =>
    w == w.roundToDouble() ? w.toInt().toString() : w.toString();

/// Parses a wage typed by the admin: 0 to 1000, "," or "." as the separator.
double? parseWage(String text) {
  final v = double.tryParse(westernDigits(text.trim()).replaceAll(',', '.'));
  if (v == null || v < 0 || v > 1000) return null;
  return v;
}

/// The "add staff" dialog. It owns its text controllers: created in
/// [initState] and disposed only when the dialog's own state is removed, so
/// the closing animation never touches a disposed controller.
class AddStaffDialog extends StatefulWidget {
  const AddStaffDialog({super.key});

  @override
  State<AddStaffDialog> createState() => _AddStaffDialogState();
}

class _AddStaffDialogState extends State<AddStaffDialog> {
  late final TextEditingController _name;
  late final TextEditingController _wage;
  String _role = 'staff';

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _wage = TextEditingController();
  }

  @override
  void dispose() {
    _name.dispose();
    _wage.dispose();
    super.dispose();
  }

  bool get _wageOk =>
      _wage.text.trim().isEmpty || parseWage(_wage.text) != null;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.addStaffTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(labelText: l.fullName),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _wage,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                  labelText: l.hourlyWageLabel,
                  errorText: _wageOk ? null : l.hourlyWageInvalid),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'staff', label: Text(l.roleStaff)),
                ButtonSegment(value: 'admin', label: Text(l.roleAdmin)),
              ],
              selected: {_role},
              onSelectionChanged: (s) => setState(() => _role = s.first),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.cancel)),
        FilledButton(
            onPressed: _name.text.trim().length >= 2 && _wageOk
                ? () => Navigator.of(context).pop((
                      name: _name.text.trim(),
                      role: _role,
                      wage: parseWage(_wage.text),
                    ))
                : null,
            child: Text(l.addStaffAction)),
      ],
    );
  }
}

/// Changes the hourly wage of one person. Owns its controller.
class EditWageDialog extends StatefulWidget {
  const EditWageDialog({super.key, this.initial});

  final double? initial;

  @override
  State<EditWageDialog> createState() => _EditWageDialogState();
}

class _EditWageDialogState extends State<EditWageDialog> {
  late final TextEditingController _wage;

  @override
  void initState() {
    super.initState();
    _wage = TextEditingController(
        text: widget.initial == null ? '' : _wageText(widget.initial!));
  }

  @override
  void dispose() {
    _wage.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final parsed = parseWage(_wage.text);
    return AlertDialog(
      title: Text(l.editWageAction),
      content: TextField(
        controller: _wage,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textDirection: TextDirection.ltr,
        decoration: InputDecoration(
            labelText: l.hourlyWageLabel,
            errorText: _wage.text.trim().isEmpty || parsed != null
                ? null
                : l.hourlyWageInvalid),
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.cancel)),
        FilledButton(
            onPressed: parsed == null
                ? null
                : () => Navigator.of(context).pop(parseWage(_wage.text)),
            child: Text(l.saveAction)),
      ],
    );
  }
}
