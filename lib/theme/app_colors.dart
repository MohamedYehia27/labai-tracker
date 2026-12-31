import 'package:flutter/material.dart';

/// Colour tokens of the LabAI design system: "teal & sand".
class AppColors {
  AppColors._();

  // Brand
  static const teal = Color(0xFF246C67);
  static const tealDark = Color(0xFF1F6662); // chips and icon buttons on teal
  static const tint = Color(0xFFE3F0EE);
  static const tintStrong = Color(0xFFDCEDEB);
  static const onTint = Color(0xFF1F625E);

  // Neutrals
  static const ink = Color(0xFF1C2B2E);
  static const muted = Color(0xFF5E6E74);
  static const background = Color(0xFFF3F6F5);
  static const surface = Color(0xFFFFFFFF);
  static const outline = Color(0xFFE6EDEC);

  // Actions and highlights
  static const terracotta = Color(0xFFB45E3E); // main CTA, white text
  static const sand = Color(0xFFF0DDAE); // highlight, ink text

  // Soft accents for illustrations and chips
  static const sky = Color(0xFF9BC2CF);
  static const rose = Color(0xFFD9AEA6);
  static const honey = Color(0xFFE6CB8F);
  static const mint = Color(0xFF7FB3A0);

  // Status (all pass 4.5:1 on white)
  static const available = Color(0xFF3E6E2A);
  static const lowStock = Color(0xFF9C5520);
  static const unavailable = Color(0xFFB0443A);

  // AI return screen (dark)
  static const aiCard = Color(0xFF2A3B3E);
  static const aiMuted = Color(0xFFB7C6C8);
  static const aiMissing = Color(0xFFB84A40); // white text on it

  /// Parses "#RRGGBB" or "RRGGBB" from Firestore; falls back to teal.
  static Color fromHex(String? hex) {
    if (hex == null) return teal;
    final clean = hex.replaceAll('#', '').trim();
    final value =
        int.tryParse(clean.length == 6 ? 'FF$clean' : clean, radix: 16);
    return value == null ? teal : Color(value);
  }

  /// Soft tint of any colour, used when a category has no explicit tint.
  static Color softTint(Color c) =>
      Color.alphaBlend(c.withValues(alpha: 0.18), surface);
}
