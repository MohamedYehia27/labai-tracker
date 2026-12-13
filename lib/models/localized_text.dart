import 'dart:ui' show Locale;

/// A text with translations, stored in Firestore as `{en: ..., ar: ..., he: ...}`.
/// Reads a plain string too (old documents), treating it as English.
class LText {
  const LText(this._values);

  const LText.empty() : _values = const {};

  factory LText.fromRaw(Object? raw) {
    if (raw is String) return LText({'en': raw});
    if (raw is Map) {
      return LText({
        for (final e in raw.entries)
          if (e.value is String) e.key.toString(): e.value as String,
      });
    }
    return const LText.empty();
  }

  final Map<String, String> _values;

  bool get isEmpty => _values.isEmpty;

  /// Text for a language code, falling back to English, then to any value.
  String of(String languageCode) =>
      _values[languageCode] ??
      _values['en'] ??
      (_values.isEmpty ? '' : _values.values.first);

  String get en => of('en');

  Map<String, String> toMap() => Map.of(_values);

  @override
  bool operator ==(Object other) =>
      other is LText && other.toMap().toString() == _values.toString();

  @override
  int get hashCode => _values.toString().hashCode;
}

/// Picks the translation for [locale] from a Firestore map (or plain string),
/// falling back to English when the translation is missing.
String localized(Object? raw, Locale locale) =>
    LText.fromRaw(raw).of(locale.languageCode);
