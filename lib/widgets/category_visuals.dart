import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../models/catalog.dart';
import '../theme/app_colors.dart';

/// Icon colour and tile background of a category (works for null too).
extension EquipmentCategoryColors on EquipmentCategory? {
  Color get color => AppColors.fromHex(this?.colorHex);

  Color get tintColor {
    final hex = this?.tintHex;
    return hex == null ? AppColors.softTint(color) : AppColors.fromHex(hex);
  }
}

/// Outlined icon for a category `iconKey` from Firestore.
IconData categoryIcon(String key) => switch (key) {
      'laptop' => Icons.laptop_mac_outlined,
      'desktop' => Icons.desktop_windows_outlined,
      'board' => Icons.memory_outlined,
      'sensor' => Icons.sensors_outlined,
      'meter' => Icons.speed_outlined,
      'cable' => Icons.cable_outlined,
      _ => Icons.devices_other_outlined,
    };

Color _darker(Color c, [double amount = 0.16]) {
  final hsl = HSLColor.fromColor(c);
  return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
}

/// Simple vector illustration of a category (laptop, board, sensor, meter...)
/// drawn in the category colour. If [imageUrl] is set, the real picture is
/// shown instead and the vector is the fallback while it loads or fails.
class EquipmentIllustration extends StatelessWidget {
  const EquipmentIllustration({
    super.key,
    required this.iconKey,
    required this.color,
    this.size = 64,
    this.imageUrl,
  });

  final String iconKey;
  final Color color;
  final double size;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final vector = CustomPaint(
      size: Size.square(size),
      painter: _IllustrationPainter(iconKey, color),
    );
    final url = imageUrl;
    if (url == null || url.isEmpty) return vector;
    return SizedBox.square(
      dimension: size,
      child: Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => vector,
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : vector,
      ),
    );
  }
}

class _IllustrationPainter extends CustomPainter {
  _IllustrationPainter(this.kind, this.color);

  final String kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    final fill = Paint()..color = color;
    final dark = Paint()..color = _darker(color);
    final white = Paint()..color = Colors.white.withValues(alpha: 0.9);
    final ink = Paint()..color = AppColors.ink.withValues(alpha: 0.75);
    RRect r(double x, double y, double w, double h, [double radius = 6]) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(radius));

    switch (kind) {
      case 'laptop':
        canvas.drawRRect(r(20, 22, 60, 40, 7), fill);
        canvas.drawRRect(r(25, 27, 50, 30, 4), white);
        canvas.drawRRect(r(10, 64, 80, 7, 3.5), dark);
      case 'desktop':
        canvas.drawRRect(r(16, 18, 68, 46, 7), fill);
        canvas.drawRRect(r(21, 23, 58, 36, 4), white);
        canvas.drawRect(const Rect.fromLTWH(44, 64, 12, 10), dark);
        canvas.drawRRect(r(32, 74, 36, 6, 3), dark);
      case 'board':
        canvas.drawRRect(r(12, 24, 76, 52, 8), fill);
        canvas.drawRRect(r(40, 40, 22, 22, 3), ink);
        for (var i = 0; i < 6; i++) {
          final x = lerpDouble(20, 76, i / 5)!;
          canvas.drawRect(Rect.fromLTWH(x, 28, 4, 6), white);
          canvas.drawRect(Rect.fromLTWH(x, 66, 4, 6), white);
        }
        canvas.drawCircle(const Offset(24, 50), 4, white);
      case 'sensor':
        canvas.drawRRect(r(28, 14, 44, 62, 8), fill);
        canvas.drawCircle(const Offset(50, 36), 12, white);
        canvas.drawCircle(const Offset(50, 36), 5, dark);
        for (var i = 0; i < 3; i++) {
          canvas.drawRect(Rect.fromLTWH(36.0 + i * 12, 76, 5, 12), dark);
        }
      case 'meter':
        canvas.drawRRect(r(22, 12, 56, 76, 9), fill);
        canvas.drawRRect(r(30, 20, 40, 20, 4), white);
        canvas.drawCircle(const Offset(50, 62), 14, white);
        canvas.drawCircle(const Offset(50, 62), 6, dark);
        canvas.drawRect(const Rect.fromLTWH(48.5, 50, 3, 12), ink);
      case 'cable':
        final path = Path()
          ..moveTo(26, 30)
          ..cubicTo(26, 70, 74, 30, 74, 70);
        canvas.drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 7
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawRRect(r(19, 14, 14, 20, 3), dark);
        canvas.drawRRect(r(67, 66, 14, 20, 3), dark);
      default:
        canvas.drawRRect(r(20, 20, 60, 60, 12), fill);
    }
  }

  @override
  bool shouldRepaint(_IllustrationPainter old) =>
      old.kind != kind || old.color != color;
}
