import 'package:flutter/material.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Short helpers for reading the current language from a [BuildContext].
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// "en", "ar" or "he".
  String get lang => Localizations.localeOf(this).languageCode;

  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}

/// Languages the app supports, each named in its own language.
class AppLanguage {
  const AppLanguage(this.code, this.nativeName);

  final String code;
  final String nativeName;

  static const all = [
    AppLanguage('en', 'English'),
    AppLanguage('ar', 'العربية'),
    AppLanguage('he', 'עברית'),
  ];

  static const supportedLocales = [Locale('en'), Locale('ar'), Locale('he')];

  static bool isSupported(String? code) => all.any((l) => l.code == code);
}

/// Replaces Arabic-Indic and Persian digits with 0-9, so numbers look the
/// same in every language.
String westernDigits(String input) {
  final b = StringBuffer();
  for (final unit in input.runes) {
    if (unit >= 0x0660 && unit <= 0x0669) {
      b.writeCharCode(unit - 0x0660 + 0x30);
    } else if (unit >= 0x06F0 && unit <= 0x06F9) {
      b.writeCharCode(unit - 0x06F0 + 0x30);
    } else {
      b.writeCharCode(unit);
    }
  }
  return b.toString();
}
