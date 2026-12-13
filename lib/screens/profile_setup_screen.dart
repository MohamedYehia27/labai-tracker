import 'package:flutter/material.dart';

import '../app/services.dart';
import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../widgets/messages.dart';
import '../widgets/primary_cta_button.dart';

/// First run: the student enters a name and student number.
/// The name is saved on every loan for the staff.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.uid});

  final String uid;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _studentNo = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _studentNo.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await Services.auth.saveProfile(
        uid: widget.uid,
        fullName: _name.text,
        studentNo: westernDigits(_studentNo.text),
        language: Services.locale.code,
      );
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.welcomeTitle)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(l.fillDetails,
                style: const TextStyle(
                    color: AppColors.muted, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: l.fullName),
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().length < 2)
                  ? l.enterFullName
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _studentNo,
              decoration: InputDecoration(labelText: l.studentNumber),
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.start,
              keyboardType: TextInputType.number,
              validator: (v) =>
                  RegExp(r'^[0-9]{6,9}$').hasMatch(westernDigits(v?.trim() ?? ''))
                      ? null
                      : l.studentNoInvalid,
            ),
            const SizedBox(height: 24),
            PrimaryCtaButton(
              label: l.saveContinue,
              icon: Icons.arrow_forward_rounded,
              busy: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
