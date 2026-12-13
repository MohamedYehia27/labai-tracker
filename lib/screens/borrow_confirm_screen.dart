import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../domain/loan_rules.dart';
import '../models/app_user.dart';
import '../models/item.dart';
import '../widgets/messages.dart';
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
          icon: const Icon(Icons.check_circle, size: 40),
          title: const Text('ההשאלה נרשמה'),
          content: Text(
            '${loan.itemName}, קוד ${loan.itemCode}.\n'
            'החזרה עד ${formatDateTime(loan.dueAt)}.\n'
            'מצאתם רכיב חסר או פגום? אפשר לדווח עליו במסך ההשאלות שלי, '
            'עד 24 שעות מעכשיו.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('סגירה'),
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
      appBar: AppBar(title: const Text('אישור השאלה')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(item.name, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Row(children: [
            StatusChip(status: item.status),
            const SizedBox(width: 12),
            Text('קוד ${item.code}'),
          ]),
          const SizedBox(height: 16),
          if (blockReason == null) ...[
            Text('מועד ההחזרה: ${formatDateTime(due)}'),
            const SizedBox(height: 16),
            const Text('לפני האישור, ודאו שהפריט כולל את הרכיבים:'),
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
          FilledButton(
            onPressed: (_busy || blockReason != null) ? null : _confirm,
            child: _busy
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('אישור השאלה'),
          ),
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            child: const Text('ביטול'),
          ),
        ],
      ),
    );
  }
}
