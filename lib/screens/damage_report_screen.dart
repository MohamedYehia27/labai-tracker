import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../domain/loan_rules.dart';
import '../l10n/l10n.dart';
import '../models/item.dart';
import '../models/loan.dart';
import '../theme/app_colors.dart';
import '../widgets/messages.dart';
import '../widgets/primary_cta_button.dart';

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
      showMessage(context, context.l10n.reportSaved);
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final deadline =
        widget.loan.borrowedAt.add(LoanRules.damageReportWindow);
    final l = context.l10n;
    final lang = context.lang;
    return Scaffold(
      appBar: AppBar(title: Text(l.reportDamageAction)),
      body: FutureBuilder<Item?>(
        future: _item,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
                icon: Icons.error_outline,
                message: friendlyError(context, snapshot.error!));
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final item = snapshot.data;
          if (item == null) {
            return EmptyState(
                icon: Icons.error_outline, message: l.itemNotFound);
          }
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('${item.titleFor(lang)} · ${item.code}',
                    style: Theme.of(context).textTheme.titleMedium),
                Text(l.canReportUntil(formatDateTime(deadline, lang)),
                    style: const TextStyle(
                        color: AppColors.muted, fontWeight: FontWeight.w600)),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  initialValue: _component,
                  decoration: InputDecoration(labelText: l.componentLabel),
                  items: [
                    for (final c in item.components)
                      DropdownMenuItem(
                          value: c.name, child: Text(c.labelFor(lang))),
                  ],
                  onChanged: (v) => setState(() => _component = v),
                  validator: (v) => v == null ? l.chooseComponent : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l.whatFound,
                    hintText: l.whatFoundHint,
                  ),
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? l.describeProblem
                      : null,
                ),
                const SizedBox(height: 24),
                PrimaryCtaButton(
                  label: l.sendReport,
                  icon: Icons.send_rounded,
                  busy: _busy,
                  onPressed: _submit,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
