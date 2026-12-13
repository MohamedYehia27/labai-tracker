import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../domain/loan_rules.dart';
import '../models/item.dart';
import '../models/loan.dart';
import '../widgets/messages.dart';

/// S-10, feature F3 (FR-13): report a component that was already missing or
/// damaged at pickup, within 24 hours. A reported component is not charged
/// to the student at return.
class DamageReportScreen extends StatefulWidget {
  const DamageReportScreen({super.key, required this.loan});

  final Loan loan;

  @override
  State<DamageReportScreen> createState() => _DamageReportScreenState();
}

class _DamageReportScreenState extends State<DamageReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  late final Future<Item?> _item =
      Services.items.watchItem(widget.loan.itemId).first;
  String? _component;
  bool _busy = false;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await Services.damage.report(
        loan: widget.loan,
        componentName: _component!,
        description: _description.text,
      );
      if (!mounted) return;
      showMessage(context, 'הדיווח נשמר. הרכיב לא ייזקף לחובתך בהחזרה.');
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final deadline =
        widget.loan.borrowedAt.add(LoanRules.damageReportWindow);
    return Scaffold(
      appBar: AppBar(title: const Text('דיווח על נזק קיים')),
      body: FutureBuilder<Item?>(
        future: _item,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
                icon: Icons.error_outline,
                message: friendlyError(snapshot.error!));
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final item = snapshot.data;
          if (item == null) {
            return const EmptyState(
                icon: Icons.error_outline, message: 'הפריט לא נמצא.');
          }
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('${item.name} · ${item.code}',
                    style: Theme.of(context).textTheme.titleMedium),
                Text('אפשר לדווח עד ${formatDateTime(deadline)}.'),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  initialValue: _component,
                  decoration: const InputDecoration(labelText: 'רכיב'),
                  items: [
                    for (final c in item.components)
                      DropdownMenuItem(value: c.name, child: Text(c.name)),
                  ],
                  onChanged: (v) => setState(() => _component = v),
                  validator: (v) => v == null ? 'יש לבחור רכיב' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'מה מצאתם?',
                    hintText: 'לדוגמה: חסר חיישן אחד, הכבל קרוע',
                  ),
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'יש לתאר את הבעיה, לפחות 5 תווים'
                      : null,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: const Text('שליחת דיווח'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
