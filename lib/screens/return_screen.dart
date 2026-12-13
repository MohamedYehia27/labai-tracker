import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../domain/loan_rules.dart';
import '../models/app_user.dart';
import '../models/item.dart';
import '../models/loan.dart';
import '../widgets/messages.dart';

/// S-7 in Sprint 01, feature F3: return with a component checklist.
/// The photo check by the AI model (FR-9, FR-10) replaces this checklist
/// in a later sprint; the outcome rules stay the same.
class ReturnScreen extends StatefulWidget {
  const ReturnScreen({super.key, required this.user, required this.loan});

  final AppUser user;
  final Loan loan;

  @override
  State<ReturnScreen> createState() => _ReturnScreenState();
}

class _ReturnScreenState extends State<ReturnScreen> {
  late final Future<_ReturnData> _data = _load();
  final Set<String> _confirmed = {};
  bool _busy = false;

  Future<_ReturnData> _load() async {
    final item = await Services.items.watchItem(widget.loan.itemId).first;
    final reported = await Services.damage.reportedComponents(
      uid: widget.user.uid,
      loanId: widget.loan.id,
    );
    if (item == null) throw StateError('item missing');
    return _ReturnData(item: item, reported: reported);
  }

  Future<void> _submit(_ReturnData data) async {
    setState(() => _busy = true);
    try {
      final outcome = await Services.loans.returnItem(
        loan: widget.loan,
        expected: data.item.components,
        confirmed: _confirmed,
        reportedPreExisting: data.reported,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: Icon(outcome.complete ? Icons.check_circle : Icons.info,
              size: 40),
          title: Text(outcome.complete
              ? 'ההחזרה הושלמה'
              : 'ההחזרה הועברה לבדיקת צוות'),
          content: Text(outcome.complete
              ? 'כל הרכיבים אושרו. ההשאלה נסגרה והפריט זמין שוב.'
              : 'רכיבים שלא אושרו: ${outcome.missing.join(', ')}.\n'
                  '${outcome.charged.isEmpty ? 'כל הרכיבים החסרים דווחו מראש כנזק קיים, ולא ייזקפו לחובתך.' : 'איש צוות יבדוק את הפריט ויחליט.'}'),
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
    return Scaffold(
      appBar: AppBar(title: const Text('החזרת פריט')),
      body: FutureBuilder<_ReturnData>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
                icon: Icons.error_outline,
                message: friendlyError(snapshot.error!));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!;
          final loan = widget.loan;
          final allConfirmed =
              _confirmed.length == data.item.components.length;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('${loan.itemName} · ${loan.itemCode}',
                  style: Theme.of(context).textTheme.titleLarge),
              Text('הושאל ${formatDateTime(loan.borrowedAt)} · '
                  'החזרה עד ${formatDateTime(loan.dueAt)}'),
              if (LoanRules.isOverdue(loan.dueAt, DateTime.now()))
                Text('ההחזרה באיחור.',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error)),
              const SizedBox(height: 16),
              const Text('סמנו כל רכיב שנמצא בפריט שאתם מחזירים:'),
              for (final c in data.item.components)
                CheckboxListTile(
                  value: _confirmed.contains(c.name),
                  onChanged: _busy
                      ? null
                      : (v) => setState(() {
                            if (v == true) {
                              _confirmed.add(c.name);
                            } else {
                              _confirmed.remove(c.name);
                            }
                          }),
                  title: Text('${c.name} × ${c.quantity}'),
                  subtitle: data.reported.contains(c.name)
                      ? const Text('דווח כנזק קיים')
                      : null,
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : () => _submit(data),
                child: Text(allConfirmed
                    ? 'אישור החזרה'
                    : 'החזרה ושליחה לבדיקת צוות'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReturnData {
  const _ReturnData({required this.item, required this.reported});

  final Item item;
  final Set<String> reported;
}
