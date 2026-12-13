import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../domain/loan_rules.dart';
import '../models/app_user.dart';
import '../models/loan.dart';
import 'catalog_screen.dart';
import 'my_loans_screen.dart';
import 'scan_flow.dart';

/// S-2: home with bottom navigation to the catalog (S-3) and my loans (S-9).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.user});

  final AppUser user;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _HomeTab(user: widget.user, onOpenLoans: () => setState(() => _tab = 2)),
      CatalogScreen(user: widget.user),
      MyLoansScreen(user: widget.user),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'בית'),
          NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined), label: 'קטלוג'),
          NavigationDestination(
              icon: Icon(Icons.assignment_outlined), label: 'ההשאלות שלי'),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.user, required this.onOpenLoans});

  final AppUser user;
  final VoidCallback onOpenLoans;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('שלום, ${user.firstName}', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 16),
        StreamBuilder<List<Loan>>(
          stream: Services.loans.watchMyLoans(user.uid),
          builder: (context, snapshot) {
            final active =
                (snapshot.data ?? const <Loan>[]).where((l) => l.isActive);
            if (active.isEmpty) return const SizedBox.shrink();
            final next = active.reduce(
                (a, b) => a.dueAt.isBefore(b.dueAt) ? a : b);
            final now = DateTime.now();
            final overdue = LoanRules.isOverdue(next.dueAt, now);
            return Card(
              color: overdue
                  ? theme.colorScheme.errorContainer
                  : theme.colorScheme.secondaryContainer,
              child: ListTile(
                leading: Icon(overdue ? Icons.warning_amber : Icons.schedule),
                title: Text('תזכורת: ${next.itemName}'),
                subtitle: Text(
                  'החזרה עד ${formatDateTime(next.dueAt)}, '
                  '${formatRemaining(next.dueAt, now)}',
                ),
                onTap: onOpenLoans,
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 64,
          child: FilledButton.icon(
            onPressed: () => openScanFlow(context, user),
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('סריקת קוד: השאלה או החזרה',
                style: TextStyle(fontSize: 17)),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'סורקים את הקוד שעל הפריט. אם הפריט מושאל אליכם, נפתח מסך ההחזרה. '
          'אחרת נפתח מסך אישור ההשאלה.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
