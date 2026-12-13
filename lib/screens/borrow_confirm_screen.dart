import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../domain/loan_rules.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/item.dart';
import '../theme/app_colors.dart';
import '../widgets/messages.dart';
import '../widgets/primary_cta_button.dart';
import '../widgets/status_chip.dart';

/// S-6, feature F2 (FR-5, FR-6): confirm a scanned borrow.
class BorrowConfirmScreen extends StatefulWidget {
  const BorrowConfirmScreen({super.key, required this.user, required this.item});

  final AppUser user;
  final Item item;

  @override
  State<BorrowConfirmScreen> createState() => _BorrowConfirmScreenState();
}

class _BorrowConfirmScreenState extends State<BorrowConfirmScreen> {
  bool _busy = false;

  Future<void> _confirm() async {
    setState(() => _busy = true);
    try {
      final loan =
          await Services.loans.borrow(item: widget.item, user: widget.user);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.check_circle_outline_rounded,
              size: 40, color: AppColors.teal),
          title: Text(context.l10n.loanRecorded),
          content: Text(context.l10n.loanRecordedBody(
            loan.titleFor(context.lang),
            loan.itemCode,
            formatDateTime(loan.dueAt, context.lang),
          )),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.l10n.close),
            ),
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final due = LoanRules.dueDate(item.category, DateTime.now());
    final block = LoanRules.borrowBlock(
      status: item.status,
      needsApproval: item.needsApproval,
      activeLoans: 0,
    );
    final l = context.l10n;
    final lang = context.lang;
    return Scaffold(
      appBar: AppBar(title: Text(l.confirmLoanTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(item.titleFor(lang), style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Row(children: [
            StatusChip(status: item.status),
            const SizedBox(width: 12),
            Text(l.codeLabel(item.code),
                style: const TextStyle(
                    color: AppColors.muted, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 16),
          if (block == null) ...[
            Text(l.returnByLabel(formatDateTime(due, lang)),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Text(l.checkIncludes,
                style: const TextStyle(
                    color: AppColors.muted, fontWeight: FontWeight.w600)),
            for (final c in item.components)
              Text('• ${c.labelFor(lang)} × ${c.quantity}'),
          ] else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(borrowBlockMessage(context, block, item.status)),
              ),
            ),
          const SizedBox(height: 24),
          PrimaryCtaButton(
            label: l.confirmLoanTitle,
            icon: Icons.check_rounded,
            busy: _busy,
            onPressed: block != null ? null : _confirm,
          ),
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            child: Text(l.cancel),
          ),
        ],
      ),
    );
  }
}
