import 'package:flutter/material.dart';

import '../data/loan_repository.dart';

/// Turns any error into a short Hebrew message (NFR-15).
String friendlyError(Object error) {
  if (error is LoanException) return error.message;
  final text = error.toString();
  if (text.contains('permission-denied')) {
    return 'אין הרשאה לפעולה הזו. בדקו את כללי האבטחה של Firestore.';
  }
  if (text.contains('unavailable') || text.contains('network')) {
    return 'אין חיבור לשרת. בדקו את החיבור לאינטרנט ונסו שוב.';
  }
  return 'משהו השתבש. נסו שוב בעוד רגע.';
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
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
