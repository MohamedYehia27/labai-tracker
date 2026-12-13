import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/loan_rules.dart';
import '../models/app_user.dart';
import '../models/enums.dart';
import '../models/item.dart';
import '../widgets/messages.dart';
import '../widgets/status_chip.dart';
import 'scan_flow.dart';

/// S-4, feature F1 (FR-4): live item page with status, location and components.
class ItemDetailsScreen extends StatelessWidget {
  const ItemDetailsScreen({super.key, required this.itemId, required this.user});

  final String itemId;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Item?>(
      stream: Services.items.watchItem(itemId),
      builder: (context, snapshot) {
        final item = snapshot.data;
        return Scaffold(
          appBar: AppBar(title: Text(item?.name ?? 'פרטי פריט')),
          body: snapshot.hasError
              ? EmptyState(
                  icon: Icons.cloud_off,
                  message: friendlyError(snapshot.error!))
              : item == null
                  ? const Center(child: CircularProgressIndicator())
                  : _Body(item: item, user: user),
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.item, required this.user});

  final Item item;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final blockReason = LoanRules.borrowBlockReason(
      status: item.status,
      needsApproval: item.needsApproval,
      activeLoans: 0,
    );
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            StatusChip(status: item.status),
            const SizedBox(width: 12),
            Expanded(
              child: Text('קוד ${item.code} · ${item.shelf}',
                  style: theme.textTheme.bodyMedium),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text('סוג: ${item.category.label}'),
        if (item.category == ItemCategory.kit)
          Text('משך השאלה: '
              '${LoanRules.loanDuration(item.category).inHours} שעות'),
        const SizedBox(height: 20),
        Text('רכיבים (${item.components.length})',
            style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final c in item.components)
          ListTile(
            dense: true,
            leading: const Icon(Icons.check_box_outline_blank),
            title: Text(c.name),
            trailing: Text('× ${c.quantity}'),
          ),
        const SizedBox(height: 20),
        if (blockReason != null)
          Card(
            color: theme.colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(blockReason),
            ),
          ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: blockReason == null
              ? () => openScanFlow(context, user)
              : null,
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('השאלה בסריקת קוד'),
        ),
      ],
    );
  }
}
