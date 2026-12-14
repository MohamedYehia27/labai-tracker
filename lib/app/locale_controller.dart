import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n.dart';

/// Holds the language the student picked: English, Arabic or Hebrew.
/// Saved on the device (shared_preferences) and, once signed in, on the
/// student's profile (`users/{uid}.language`).
class LocaleController extends ChangeNotifier {
  LocaleController([this._prefs]);

  static const prefsKey = 'language';

  SharedPreferences? _prefs;
  String? _saved;
  String? _current;
  Future<void> Function(String code)? _remoteSave;

  /// True once the student chose a language on this device.
  bool get hasChosen => _saved != null;

  /// Language used by the app right now.
  String get code => _current ?? _saved ?? defaultCode();

  ui.Locale get locale => ui.Locale(code);

  /// Device language if it is one of ours, otherwise English.
  static String defaultCode([ui.Locale? device]) {
    final l = device ?? ui.PlatformDispatcher.instance.locale;
    final code = l.languageCode == 'iw' ? 'he' : l.languageCode;
    return AppLanguage.isSupported(code) ? code : 'en';
  }

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final value = _prefs!.getString(prefsKey);
    _saved = AppLanguage.isSupported(value) ? value : null;
    _current = _saved;
  }

  /// Shows a language without saving it (first-launch picker).
  void preview(String newCode) {
    if (!AppLanguage.isSupported(newCode) || newCode == code) return;
    _current = newCode;
    notifyListeners();
  }

  /// Registers how to store the language on the student's profile.
  /// Called by the auth gate once the user id is known.
  void attachProfile(Future<void> Function(String code) save) {
    _remoteSave = save;
  }

  /// Changes the language right away, then stores it.
  Future<void> select(String newCode) async {
    if (!AppLanguage.isSupported(newCode)) return;
    final changed = newCode != code || !hasChosen;
    _saved = newCode;
    _current = newCode;
    if (changed) notifyListeners();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(prefsKey, newCode);
    await syncRemote();
  }

  /// Forgets the language choice (sign out): the app returns to the language
  /// picker, like on the first launch.
  Future<void> clearChoice() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.remove(prefsKey);
    _saved = null;
    _remoteSave = null;
    notifyListeners();
  }

  /// Writes the current choice to the profile; failures are ignored because
  /// the device copy is enough to keep the app working.
  Future<void> syncRemote() async {
    final save = _remoteSave;
    final value = _saved;
    if (save == null || value == null) return;
    try {
      await save(value);
    } catch (_) {}
  }
}
