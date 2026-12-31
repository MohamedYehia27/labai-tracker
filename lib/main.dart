import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app_info.dart';
import 'app/auth_gate.dart';
import 'app/services.dart';
import 'firebase_options.dart';
import 'l10n/l10n.dart';
import 'screens/language_picker_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting();
  await Services.locale.load();
  runApp(const LabAiApp());
}

class LabAiApp extends StatelessWidget {
  const LabAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Services.locale;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => MaterialApp(
        navigatorKey: Services.navigatorKey,
        title: appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(controller.code),
        locale: controller.locale,
        supportedLocales: AppLanguage.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        // First launch: choose a language before anything else.
        home: controller.hasChosen
            ? const AuthGate()
            : const LanguagePickerScreen(),
      ),
    );
  }
}
