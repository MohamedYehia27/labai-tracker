import 'package:flutter/material.dart';

import '../app/services.dart';
import '../widgets/messages.dart';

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
      appBar: AppBar(title: const Text('ברוכים הבאים ל-LabAI Tracker')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text('לפני ההשאלה הראשונה, מלאו את הפרטים שלכם.'),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'שם מלא'),
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'יש להזין שם מלא'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _studentNo,
              decoration: const InputDecoration(labelText: 'מספר סטודנט'),
              keyboardType: TextInputType.number,
              validator: (v) => RegExp(r'^\d{6,9}$').hasMatch(v?.trim() ?? '')
                  ? null
                  : 'מספר סטודנט הוא 6 עד 9 ספרות',
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('שמירה והמשך'),
            ),
          ],
        ),
      ),
    );
  }
}
