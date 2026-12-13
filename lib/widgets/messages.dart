import 'package:flutter/material.dart';

import '../data/loan_repository.dart';
import '../theme/app_colors.dart';

/// Turns any error into a short English message (NFR-15).
String friendlyError(Object error) {
  if (error is LoanException) return error.message;
  final text = error.toString();
  if (text.contains('permission-denied')) {
    return 'Permission denied. Check the Firestore security rules.';
  }
  if (text.contains('unavailable') || text.contains('network')) {
    return 'No connection to the server. Check your internet and try again.';
  }
  return 'Something went wrong. Please try again in a moment.';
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
                color: AppColors.violetTint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: AppColors.violetOnTint),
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
                  backgroundColor: AppColors.violetTint,
                  foregroundColor: AppColors.violetOnTint,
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
