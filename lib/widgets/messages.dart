import 'package:flutter/material.dart';

import '../data/reservation_repository.dart';
import '../domain/reservation_rules.dart';
import '../l10n/l10n.dart';
import '../theme/app_colors.dart';

/// Turns any error into a short message in the chosen language (NFR-15).
String friendlyError(BuildContext context, Object error) {
  final l = context.l10n;
  if (error is ReservationException) {
    return switch (error.error) {
      ReservationError.unitNotFound => l.errItemNotFound,
      ReservationError.reservationNotFound => l.errReservationNotFound,
      ReservationError.notReserved => l.errNotReserved,
      ReservationError.notActive => l.errNotActive,
      ReservationError.expired => l.errExpired,
      ReservationError.noUnitFree => l.errNoUnitFree,
      ReservationError.maxOpen => l.errMaxOpen(ReservationRules.maxOpen),
      ReservationError.hasOverdue => l.errHasOverdue,
      ReservationError.startInPast => l.errStartInPast,
      ReservationError.startTooFar =>
        l.errStartTooFar(ReservationRules.maxDaysAhead),
      ReservationError.noDays => l.errNoDays,
      ReservationError.noPrice => l.errNoPrice,
      ReservationError.badInstallments => l.errBadInstallments,
      ReservationError.paymentNotRecorded => l.errPaymentNotRecorded,
      ReservationError.wrongModel => l.errWrongModel,
      ReservationError.unitBusy => l.errUnitBusy,
      ReservationError.unitUnavailable => l.errUnitUnavailable,
      ReservationError.cannotCancel => l.errCannotCancel,
      ReservationError.reportWindowClosed => l.errReportWindowClosed,
      ReservationError.alreadyReported => l.errAlreadyReported,
      ReservationError.tooManyInGroup => l.errTooManyInGroup,
      ReservationError.duplicateUnit => l.errDuplicateUnit,
    };
  }
  final text = error.toString();
  if (text.contains('permission-denied')) return l.errPermission;
  if (text.contains('unavailable') || text.contains('network')) {
    return l.errNetwork;
  }
  return l.errGeneric;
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
