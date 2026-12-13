import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../domain/loan_rules.dart';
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
              size: 40, color: AppColors.violet),
          title: const Text('Loan recorded'),
          content: Text(
            '${loan.itemName}, code ${loan.itemCode}.\n'
            'Return by ${formatDateTime(loan.dueAt)}.\n'
            'Found a missing or damaged component? Report it in My loans '
            'within 24 hours from now.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final due = LoanRules.dueDate(item.category, DateTime.now());
    final blockReason = LoanRules.borrowBlockReason(
      status: item.status,
      needsApproval: item.needsApproval,
      activeLoans: 0,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm loan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(item.name, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Row(children: [
            StatusChip(status: item.status),
            const SizedBox(width: 12),
            Text('Code ${item.code}',
                style: const TextStyle(
                    color: AppColors.muted, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 16),
          if (blockReason == null) ...[
            Text('Return by: ${formatDateTime(due)}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            const Text('Before you confirm, check that the item includes:',
                style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
            for (final c in item.components)
              Text('• ${c.name} × ${c.quantity}'),
          ] else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(blockReason),
              ),
            ),
          const SizedBox(height: 24),
          PrimaryCtaButton(
            label: 'Confirm loan',
            icon: Icons.check_rounded,
            busy: _busy,
            onPressed: blockReason != null ? null : _confirm,
          ),
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
