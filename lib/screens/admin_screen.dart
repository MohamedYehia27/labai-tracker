import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/staff_member.dart';
import '../theme/app_colors.dart';
import '../widgets/messages.dart';
import '../widgets/skeleton.dart';
import '../widgets/status_badge.dart';

/// Admin tab: the staff list and its management. Codes are shown once, in a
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
    final result = await showDialog<({String name, String role})>(
      context: context,
      builder: (context) => const AddStaffDialog(),
    );
    if (result == null || !mounted) return;
    final fullName = result.name;
    final role = result.role;
    try {
      final code = await Services.roster
          .add(fullName: fullName, role: role, adminUid: widget.user.uid);
      if (mounted) await _showCode(fullName, code);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    }
  }

  Future<void> _toggle(StaffMember m) async {
    try {
      await Services.roster.setActive(m.code, !m.active);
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
      final code =
          await Services.roster.regenerate(member: m, adminUid: widget.user.uid);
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
                final members = snapshot.data!;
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
                      final self = m.code == own.data;
                      return _MemberCard(
                        member: m,
                        self: self,
                        onToggle: self ? null : () => _toggle(m),
                        onRegenerate: self ? null : () => _regenerate(m),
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
    required this.onToggle,
    required this.onRegenerate,
  });

  final StaffMember member;
  final bool self;
  final VoidCallback? onToggle;
  final VoidCallback? onRegenerate;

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
            const SizedBox(height: 8),
            if (self)
              Text(l.cannotDisableSelf,
                  style: const TextStyle(
                      color: AppColors.muted, fontSize: 12))
            else
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: onToggle,
                    icon: Icon(m.active
                        ? Icons.block_rounded
                        : Icons.check_circle_outline_rounded),
                    label: Text(m.active ? l.disableAction : l.enableAction),
                  ),
                  TextButton.icon(
                    onPressed: onRegenerate,
                    icon: const Icon(Icons.vpn_key_outlined),
                    label: Text(l.newCodeAction),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}


/// The "add staff" dialog. It owns its text controller: created in
/// [initState] and disposed only when the dialog's own state is removed, so
/// the closing animation never touches a disposed controller.
class AddStaffDialog extends StatefulWidget {
  const AddStaffDialog({super.key});

  @override
  State<AddStaffDialog> createState() => _AddStaffDialogState();
}

class _AddStaffDialogState extends State<AddStaffDialog> {
  late final TextEditingController _name;
  String _role = 'staff';

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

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
            onPressed: _name.text.trim().length >= 2
                ? () => Navigator.of(context)
                    .pop((name: _name.text.trim(), role: _role))
                : null,
            child: Text(l.addStaffAction)),
      ],
    );
  }
}
