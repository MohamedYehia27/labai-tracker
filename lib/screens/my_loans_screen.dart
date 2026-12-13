import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../domain/loan_rules.dart';
import '../models/app_user.dart';
import '../models/enums.dart';
import '../models/loan.dart';
import '../theme/app_colors.dart';
import '../widgets/messages.dart';
import '../widgets/skeleton.dart';
import '../widgets/stat_chip.dart';
import '../widgets/status_badge.dart';
import 'damage_report_screen.dart';
import 'return_screen.dart';

/// My loans (FR-8): stats, active loans with time progress, reserved
/// pickups and history.
class MyLoansScreen extends StatefulWidget {
  const MyLoansScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<MyLoansScreen> createState() => _MyLoansScreenState();
}

class _MyLoansScreenState extends State<MyLoansScreen> {
  late final Stream<List<Loan>> _loans =
      Services.loans.watchMyLoans(widget.user.uid);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: StreamBuilder<List<Loan>>(
        stream: _loans,
        builder: (context, snapshot) {
          final Widget body;
          if (snapshot.hasError) {
            body = EmptyState(
                icon: Icons.cloud_off_outlined,
                message: friendlyError(snapshot.error!));
          } else if (!snapshot.hasData) {
            body = const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: SkeletonList(count: 4, itemHeight: 120),
            );
          } else {
            body = _content(context, snapshot.data!);
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 130),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Text('My loans',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              ),
              body,
            ],
          );
        },
      ),
    );
  }

  Widget _content(BuildContext context, List<Loan> loans) {
    final active = loans.where((l) => l.isActive).toList();
    final reserved =
        loans.where((l) => l.status == LoanStatus.reserved).toList();
    final history = loans
        .where((l) => !l.isActive && l.status != LoanStatus.reserved)
        .toList();
    final onTime = history
        .where((l) => l.returnedAt != null && !l.returnedAt!.isAfter(l.dueAt))
        .length;

    if (loans.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 60),
        child: EmptyState(
          icon: Icons.assignment_outlined,
          message: 'No loans yet. Start from the catalog or scan an item code.',
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                  child: StatChip(
                      value: '${active.length}', label: 'Active', onDark: false)),
              const SizedBox(width: 10),
              Expanded(
                  child: StatChip(
                      value: '${reserved.length}',
                      label: 'Ready to pick up',
                      onDark: false)),
              const SizedBox(width: 10),
              Expanded(
                  child: StatChip(
                      value: '$onTime',
                      label: 'Returned on time',
                      lime: true)),
            ],
          ),
          const SizedBox(height: 24),
          _Heading('Active loans', active.length),
          if (active.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('No active loans.',
                  style: TextStyle(color: AppColors.muted)),
            ),
          for (final loan in active)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _ActiveLoanCard(loan: loan, user: widget.user),
            ),
          if (reserved.isNotEmpty) ...[
            const SizedBox(height: 24),
            _Heading('Reserved', reserved.length),
            for (final loan in reserved)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _ReservedCard(loan: loan),
              ),
          ],
          const SizedBox(height: 24),
          _Heading('History', history.length),
          for (final loan in history)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _HistoryRow(loan: loan),
            ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, this.count);

  final String text;
  final int count;

  @override
  Widget build(BuildContext context) => Text('$text ($count)',
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800));
}

class _ActiveLoanCard extends StatelessWidget {
  const _ActiveLoanCard({required this.loan, required this.user});

  final Loan loan;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final overdue = LoanRules.isOverdue(loan.dueAt, now);
    final left = loan.dueAt.difference(now);
    final dueSoon = !overdue && left.inHours < 24;
    final canReport = LoanRules.canReportDamage(loan.borrowedAt, now);
    final total = loan.dueAt.difference(loan.borrowedAt).inSeconds;
    final used = total <= 0
        ? 1.0
        : (now.difference(loan.borrowedAt).inSeconds / total).clamp(0.0, 1.0);

    final badge = overdue
        ? const StatusBadge(label: 'Overdue', color: AppColors.unavailable)
        : dueSoon
            ? const StatusBadge(
                label: 'Due today',
                color: AppColors.terracotta,
                filled: true,
                foreground: Colors.white)
            : StatusBadge(
                label: left.inDays >= 1
                    ? '${left.inDays} day${left.inDays == 1 ? '' : 's'} left'
                    : '${left.inHours} hours left',
                color: AppColors.sand,
                filled: true);
    final barColor = overdue
        ? AppColors.unavailable
        : dueSoon
            ? AppColors.terracotta
            : AppColors.teal;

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
                      Text(loan.itemName,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16)),
                      Text('Code ${loan.itemCode}',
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
                value: used,
                minHeight: 8,
                color: barColor,
                backgroundColor: AppColors.tint,
              ),
            ),
            const SizedBox(height: 8),
            Text(
                'Return by ${formatDateTime(loan.dueAt)}, '
                '${formatRemaining(loan.dueAt, now)}',
                style: const TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 12)),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: (dueSoon || overdue)
                  ? FilledButton.icon(
                      style: FilledButton.styleFrom(
                          backgroundColor: AppColors.ink),
                      onPressed: () => _openReturn(context),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Start AI return check'),
                    )
                  : OutlinedButton.icon(
                      onPressed: () => _openReturn(context),
                      icon: const Icon(Icons.assignment_return_outlined),
                      label: const Text('Return item'),
                    ),
            ),
            if (canReport)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => DamageReportScreen(loan: loan),
                  )),
                  icon: const Icon(Icons.report_gmailerrorred_outlined, size: 20),
                  label: const Text('Report existing damage'),
                ),
              )
            else
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('The 24-hour window for reporting existing damage '
                    'has closed.',
                    style: TextStyle(color: AppColors.muted, fontSize: 12)),
              ),
          ],
        ),
      ),
    );
  }

  void _openReturn(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ReturnScreen(user: user, loan: loan),
      ));
}

class _ReservedCard extends StatelessWidget {
  const _ReservedCard({required this.loan});

  final Loan loan;

  @override
  Widget build(BuildContext context) {
    final hold = loan.holdUntil;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.bookmark_border_rounded, color: AppColors.ink),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(loan.itemName,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 15)),
                Text(
                    [
                      if (loan.pickupBranch != null)
                        'Pick up at ${loan.pickupBranch}',
                      if (hold != null) 'held until ${formatDateTime(hold)}',
                    ].join(' · '),
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.loan});

  final Loan loan;

  @override
  Widget build(BuildContext context) {
    final review = loan.status == LoanStatus.inReview;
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
                  review ? Icons.hourglass_top_rounded : Icons.check_rounded,
                  color: AppColors.onTint),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${loan.itemName} · ${loan.itemCode}',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(
                    'Borrowed ${formatDateTime(loan.borrowedAt)}'
                    '${loan.returnedAt != null ? ' · Returned ${formatDateTime(loan.returnedAt!)}' : ''}'
                    '${loan.missingComponents.isNotEmpty ? '\nMissing: ${loan.missingComponents.join(', ')}' : ''}',
                    style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge(
              label: loan.status.label,
              color: review ? AppColors.lowStock : AppColors.available,
            ),
          ],
        ),
      ),
    );
  }
}
