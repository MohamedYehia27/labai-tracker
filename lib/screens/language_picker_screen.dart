import 'package:flutter/material.dart';

import '../app/locale_controller.dart';
import '../app/services.dart';
import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Three big cards, each language written in its own language.
/// Used full-screen on first launch and inside a bottom sheet from Profile.
class LanguageOptions extends StatelessWidget {
  const LanguageOptions({super.key, required this.selected, required this.onPick});

  final String selected;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final lang in AppLanguage.all) ...[
          _LanguageCard(
            language: lang,
            selected: lang.code == selected,
            onTap: () => onPick(lang.code),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // The name is shown in its own script and direction.
    final dir = language.code == 'en' ? TextDirection.ltr : TextDirection.rtl;
    return Semantics(
      button: true,
      selected: selected,
      label: language.nativeName,
      child: Material(
        color: selected ? AppColors.tint : AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 76),
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 16, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              border: Border.all(
                color: selected ? AppColors.teal : AppColors.outline,
                width: selected ? 2 : 1.5,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    language.nativeName,
                    textDirection: dir,
                    textAlign: TextAlign.start,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                  ),
                ),
                Icon(
                  selected ? Icons.check_circle : Icons.circle_outlined,
                  color: selected ? AppColors.teal : AppColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// First-launch screen. Picking a language applies it immediately, then the
/// app continues to sign-in (main.dart switches to the auth gate).
class LanguagePickerScreen extends StatefulWidget {
  const LanguagePickerScreen({super.key});

  @override
  State<LanguagePickerScreen> createState() => _LanguagePickerScreenState();
}

class _LanguagePickerScreenState extends State<LanguagePickerScreen> {
  // Highlighted from the start: device language, else English.
  late String _selected = LocaleController.defaultCode();

  void _pick(String code) {
    setState(() => _selected = code);
    // Applies the language live, so the title and button change right away.
    Services.locale.preview(code);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.language, size: 56, color: AppColors.teal),
                  const SizedBox(height: 16),
                  Text(
                    l10n.chooseLanguage,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 28),
                  LanguageOptions(selected: _selected, onPick: _pick),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => Services.locale.select(_selected),
                    child: Text(l10n.continueAction),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet for Profile → Language. Applies the choice instantly.
Future<void> showLanguageSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    builder: (context) => ListenableBuilder(
      listenable: Services.locale,
      builder: (context, _) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.chooseLanguage,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 16),
              LanguageOptions(
                selected: Services.locale.code,
                onPick: (code) {
                  Services.locale.select(code);
                  Navigator.of(context).maybePop();
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
