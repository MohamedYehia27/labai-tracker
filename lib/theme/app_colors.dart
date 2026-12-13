import 'package:flutter/material.dart';

/// Colour tokens of the LabAI design system.
class AppColors {
  AppColors._();

  // Brand
  static const violet = Color(0xFF6D3BFF);
  static const violetLight = Color(0xFF8A62FF);
  static const violetTint = Color(0xFFEDE6FF);
  static const violetOnTint = Color(0xFF4B1FD6);

  // Neutrals
  static const ink = Color(0xFF1A1530);
  static const muted = Color(0xFF6B6584);
  static const background = Color(0xFFF5F3FF);
  static const surface = Color(0xFFFFFFFF);
  static const outline = Color(0xFFE2DDF5);

  // Accents
  static const coral = Color(0xFFFF6A3D);
  static const lime = Color(0xFFC8F560);
  static const sky = Color(0xFF3BB4FF);
  static const pink = Color(0xFFFF4FA3);
  static const yellow = Color(0xFFFFC93C);
  static const mint = Color(0xFF2FBF8F);

  // Status (all pass 4.5:1 on white)
  static const available = Color(0xFF2F7A00);
  static const lowStock = Color(0xFFB54700);
  static const unavailable = Color(0xFFC0392B);

  /// Parses "#RRGGBB" or "RRGGBB" from Firestore; falls back to violet.
  static Color fromHex(String? hex) {
    if (hex == null) return violet;
    final clean = hex.replaceAll('#', '').trim();
    final value = int.tryParse(clean.length == 6 ? 'FF$clean' : clean, radix: 16);
    return value == null ? violet : Color(value);
  }

  /// Soft tint of an accent colour, used behind icons and illustrations.
  static Color tint(Color c) => Color.alphaBlend(c.withValues(alpha: 0.18), surface);
}
