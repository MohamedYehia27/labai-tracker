import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../domain/loan_rules.dart';
import '../models/app_user.dart';
import '../models/enums.dart';
import '../models/loan.dart';
import '../widgets/messages.dart';
import 'damage_report_screen.dart';
import 'return_screen.dart';

/// S-9, feature F3 (FR-8): active loans with due dates, then history.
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
    return StreamBuilder<List<Loan>>(
      stream: _loans,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return EmptyState(
              icon: Icons.cloud_off, message: friendlyError(snapshot.error!));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final loans = snapshot.data!;
        if (loans.isEmpty) {
          return const EmptyState(
            icon: Icons.assignment_outlined,
            message: 'עדיין אין השאלות. אפשר להתחיל מהקטלוג או מסריקת קוד.',
          );
        }
        final active = loans.where((l) => l.isActive).toList();
        final history = loans.where((l) => !l.isActive).toList();
        final theme = Theme.of(context);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('השאלות פעילות (${active.length})',
                style: theme.textTheme.titleMedium),
            if (active.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('אין השאלות פעילות.'),
              ),
            for (final loan in active)
              _ActiveLoanCard(loan: loan, user: widget.user),
            const SizedBox(height: 20),
            Text('היסטוריה (${history.length})',
                style: theme.textTheme.titleMedium),
            for (final loan in history)
              Card(
                child: ListTile(
                  title: Text('${loan.itemName} · ${loan.itemCode}'),
                  subtitle: Text(
                    'הושאל ${formatDateTime(loan.borrowedAt)}'
                    '${loan.returnedAt != null ? ' · הוחזר ${formatDateTime(loan.returnedAt!)}' : ''}'
                    '${loan.missingComponents.isNotEmpty ? '\nחסר: ${loan.missingComponents.join(', ')}' : ''}',
                  ),
                  trailing: Text(loan.status.label),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ActiveLoanCard extends StatelessWidget {
  const _ActiveLoanCard({required this.loan, required this.user});

  final Loan loan;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final overdue = LoanRules.isOverdue(loan.dueAt, now);
    final canReport = LoanRules.canReportDamage(loan.borrowedAt, now);
    final theme = Theme.of(context);
    return Card(
      color: overdue ? theme.colorScheme.errorContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${loan.itemName} · ${loan.itemCode}',
                style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text('החזרה עד ${formatDateTime(loan.dueAt)}, '
                '${formatRemaining(loan.dueAt, now)}'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ReturnScreen(user: user, loan: loan),
                  )),
                  child: const Text('החזרה'),
                ),
                if (canReport)
                  OutlinedButton(
                    onPressed: () =>
                        Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => DamageReportScreen(loan: loan),
                    )),
                    child: const Text('דיווח על נזק קיים'),
                  ),
              ],
            ),
            if (!canReport)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('חלון הדיווח על נזק קיים, 24 שעות, נסגר.',
                    style: theme.textTheme.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}
