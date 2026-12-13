import 'package:flutter/material.dart';

import '../app/services.dart';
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
        studentNo: _studentNo.text,
      );
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welcome to LabAI Tracker')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text('Before your first loan, fill in your details.',
                style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Full name'),
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'Enter your full name'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _studentNo,
              decoration: const InputDecoration(labelText: 'Student number'),
              keyboardType: TextInputType.number,
              validator: (v) => RegExp(r'^\d{6,9}$').hasMatch(v?.trim() ?? '')
                  ? null
                  : 'A student number has 6 to 9 digits',
            ),
            const SizedBox(height: 24),
            PrimaryCtaButton(
              label: 'Save and continue',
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
