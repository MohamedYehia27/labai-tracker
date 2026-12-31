import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Material 3 theme, teal primary and terracotta call-to-action.
/// Font per language: Plus Jakarta Sans (en), IBM Plex Sans Arabic (ar),
/// Rubik (he).
class AppTheme {
  AppTheme._();

  static const double cardRadius = 20;
  static const double buttonRadius = 18;
  static const double chipRadius = 12;
  static const double headerRadius = 32;

  static TextTheme _fontFor(String lang, TextTheme base) => switch (lang) {
        'ar' => GoogleFonts.ibmPlexSansArabicTextTheme(base),
        'he' => GoogleFonts.rubikTextTheme(base),
        _ => GoogleFonts.plusJakartaSansTextTheme(base),
      };

  static ThemeData light([String lang = 'en']) {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.teal,
      onPrimary: Colors.white,
      primaryContainer: AppColors.tint,
      onPrimaryContainer: AppColors.onTint,
      secondary: AppColors.terracotta,
      // White on terracotta is 4.5:1.
      onSecondary: Colors.white,
      secondaryContainer: AppColors.sand,
      onSecondaryContainer: AppColors.ink,
      tertiary: AppColors.sky,
      onTertiary: AppColors.ink,
      error: AppColors.unavailable,
      onError: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.muted,
      outline: AppColors.muted,
      outlineVariant: AppColors.outline,
      surfaceContainerHighest: AppColors.tint,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
    );
    // Arabic and Hebrew glyphs are taller; a little more line height keeps
    // accents and descenders from being clipped.
    final text = _fontFor(lang, base.textTheme).apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
      heightFactor: lang == 'en' ? 1.0 : 1.12,
    );

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      textTheme: text,
      primaryTextTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: AppColors.ink,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          backgroundColor: AppColors.teal,
          foregroundColor: Colors.white,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 52),
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.outline, width: 1.5),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: AppColors.onTint,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: border(AppColors.outline),
        enabledBorder: border(AppColors.outline),
        focusedBorder: border(AppColors.teal, 2),
        errorBorder: border(AppColors.unavailable),
        focusedErrorBorder: border(AppColors.unavailable, 2),
        hintStyle: const TextStyle(color: AppColors.muted),
        labelStyle: const TextStyle(color: AppColors.muted),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(chipRadius),
        ),
        side: BorderSide.none,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: AppColors.teal),
      dividerTheme: const DividerThemeData(color: AppColors.outline),
    );
  }
}
