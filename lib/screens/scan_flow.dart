import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/loan_rules.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/loan.dart';
import '../widgets/messages.dart';
import 'borrow_confirm_screen.dart';
import 'return_screen.dart';
import 'scan_screen.dart';

/// Opens the scanner (S-5) and routes the result:
/// the student's own active loan of this item → return (S-7),
/// anything else → borrow confirmation (S-6).
Future<void> openScanFlow(BuildContext context, AppUser user) async {
  final raw = await Navigator.of(context).push<String>(
    MaterialPageRoute(builder: (_) => const ScanScreen()),
  );
  if (raw == null || !context.mounted) return;
  await routeScannedCode(context, user, raw);
}

Future<void> routeScannedCode(
    BuildContext context, AppUser user, String raw) async {
  final code = LoanRules.normalizeCode(raw);
  try {
    final item = await Services.items.findByCode(code);
    if (!context.mounted) return;
    if (item == null) {
      showMessage(context, context.l10n.codeNotRecognised(code), error: true);
      return;
    }
    final loans = await Services.loans.watchMyLoans(user.uid).first;
    if (!context.mounted) return;
    final Loan? myActive = loans
        .where((loan) => loan.isActive && loan.itemId == item.id)
        .firstOrNull;
    final Widget next = myActive != null
        ? ReturnScreen(user: user, loan: myActive)
        : BorrowConfirmScreen(user: user, item: item);
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => next));
  } catch (e) {
    if (context.mounted) showMessage(context, friendlyError(context, e), error: true);
  }
}
