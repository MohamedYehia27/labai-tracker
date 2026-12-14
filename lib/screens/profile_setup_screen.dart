import 'package:flutter/material.dart';

import '../app/app_info.dart';
import '../app/services.dart';
import '../data/auth_service.dart';
import '../domain/staff_code.dart';
import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../widgets/messages.dart';
import '../widgets/primary_cta_button.dart';
import 'language_picker_screen.dart';

enum _Who { student, staff, admin }

/// Signs a staff member or admin in; replaceable in tests.
typedef StaffLogin = Future<void> Function({
  required String uid,
  required String fullName,
  required String code,
  required String role,
  String? language,
});

/// First run, after the language: "Who are you?". A student enters a name and
/// student number. A lab staff member enters a name and a 6-digit login code
/// from the admin; an admin uses the third option. The rules accept a code
/// only for an active roster entry with the chosen role.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.uid, this.staffLogin});

  final String uid;

  /// Defaults to [AuthService.saveStaffProfile].
  final StaffLogin? staffLogin;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _studentNo = TextEditingController();
  final _code = TextEditingController();
  _Who? _who;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _studentNo.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      if (_who == _Who.student) {
        await Services.auth.saveProfile(
          uid: widget.uid,
          fullName: _name.text,
          studentNo: westernDigits(_studentNo.text),
          language: Services.locale.code,
        );
      } else {
        final login = widget.staffLogin ?? Services.auth.saveStaffProfile;
        await login(
          uid: widget.uid,
          fullName: _name.text,
          code: StaffCode.normalize(_code.text),
          role: _who == _Who.admin ? 'admin' : 'staff',
          language: Services.locale.code,
        );
      }
    } on InvalidStaffCodeException {
      if (mounted) {
        showMessage(
            context,
            _who == _Who.admin
                ? context.l10n.adminCodeNotAdmin
                : context.l10n.staffCodeUseAdmin,
            error: true);
      }
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_who == null) return _choice(context);
    final admin = _who == _Who.admin;
    final staff = _who != _Who.student;
    return Scaffold(
      appBar: AppBar(
        title: Text(admin
            ? l.adminLoginTitle
            : staff
                ? l.staffLoginTitle
                : l.welcomeTo(appName)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: l.back,
          onPressed: _saving ? null : () => setState(() => _who = null),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
                admin
                    ? l.adminLoginHint
                    : staff
                        ? l.staffLoginHint
                        : l.fillDetails,
                style: const TextStyle(
                    color: AppColors.muted, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: l.fullName),
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().length < 2) ? l.enterFullName : null,
            ),
            const SizedBox(height: 16),
            if (!staff)
              TextFormField(
                controller: _studentNo,
                decoration: InputDecoration(labelText: l.studentNumber),
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.start,
                keyboardType: TextInputType.number,
                validator: (v) => RegExp(r'^[0-9]{6,9}$')
                        .hasMatch(westernDigits(v?.trim() ?? ''))
                    ? null
                    : l.studentNoInvalid,
              )
            else
              TextFormField(
                controller: _code,
                decoration: InputDecoration(labelText: l.staffCodeLabel),
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.start,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: StaffCode.length,
                validator: (v) =>
                    StaffCode.isValid(StaffCode.normalize(v ?? ''))
                        ? null
                        : l.staffCodeWrong,
              ),
            const SizedBox(height: 24),
            PrimaryCtaButton(
              label: staff ? l.staffLoginAction : l.saveContinue,
              icon: Icons.arrow_forward_rounded,
              busy: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _choice(BuildContext context) {
    final l = context.l10n;
    Widget option(IconData icon, String label, String hint, _Who who) => Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _who = who),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                        color: AppColors.tint,
                        borderRadius: BorderRadius.circular(16)),
                    child: Icon(icon, color: AppColors.onTint, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800)),
                        Text(hint,
                            style: const TextStyle(
                                color: AppColors.muted,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Language button in the top corner (the end side: right in
            // English, left in Arabic and Hebrew).
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: IconButton(
                key: const ValueKey('language-button'),
                tooltip: l.chooseLanguage,
                icon: const Icon(Icons.language, size: 28),
                onPressed: () => showLanguageSheet(context),
              ),
            ),
            const SizedBox(height: 40),
            Text(l.welcomeTo(appName),
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Text(l.whoAreYou,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted)),
            const SizedBox(height: 28),
            option(Icons.school_outlined, l.iAmStudent, l.iAmStudentHint,
                _Who.student),
            const SizedBox(height: 14),
            option(
                Icons.badge_outlined, l.iAmStaff, l.iAmStaffHint, _Who.staff),
            const SizedBox(height: 14),
            option(Icons.admin_panel_settings_outlined, l.iAmAdmin,
                l.iAmAdminHint, _Who.admin),
          ],
        ),
      ),
    );
  }
}
