import 'package:flutter/material.dart';

import '../data/loan_repository.dart';
import '../l10n/l10n.dart';
import '../domain/loan_rules.dart';
import '../l10n/labels.dart';
import '../models/enums.dart';
import '../theme/app_colors.dart';

/// Turns any error into a short message in the chosen language (NFR-15).
String friendlyError(BuildContext context, Object error) {
  final l = context.l10n;
  if (error is LoanException) {
    return switch (error.error) {
      LoanError.itemNotFound => l.errItemNotFound,
      LoanError.itemOnLoan => l.errItemOnLoan,
      LoanError.loanNotFound => l.errLoanNotFound,
      LoanError.loanReturned => l.errLoanReturned,
      LoanError.reportWindowClosed => l.errReportWindowClosed,
      LoanError.alreadyReported => l.errAlreadyReported,
      LoanError.notAvailable => l.errNotAvailable(
          error.status?.text(l) ?? l.statusBroken),
      LoanError.needsApproval => l.errNeedsApproval,
      LoanError.maxLoans => l.errMaxLoans(LoanRules.maxActiveLoans),
    };
  }
  final text = error.toString();
  if (text.contains('permission-denied')) return l.errPermission;
  if (text.contains('unavailable') || text.contains('network')) {
    return l.errNetwork;
  }
  return l.errGeneric;
}

/// Translated explanation of why a borrow is refused.
String borrowBlockMessage(
    BuildContext context, BorrowBlock block, ItemStatus status) {
  final l = context.l10n;
  return switch (block) {
    BorrowBlock.notAvailable => l.errNotAvailable(status.text(l)),
    BorrowBlock.needsApproval => l.errNeedsApproval,
    BorrowBlock.maxLoans => l.errMaxLoans(LoanRules.maxActiveLoans),
  };
}

void showMessage(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null,
    ));
}

/// Centered message with an optional action, for empty and error states.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.tint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: AppColors.onTint),
            ),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                    height: 1.4)),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.tint,
                  foregroundColor: AppColors.onTint,
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
