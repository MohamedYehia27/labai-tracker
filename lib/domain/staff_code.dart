import 'dart:math';

/// Staff login codes: six digits, kept as the id of a `staffRoster` document.
/// Pure Dart so the format and the generator are unit tested.
class StaffCode {
  StaffCode._();

  static const int length = 6;

  /// Digits only (Arabic-Indic digits are converted), exactly [length] long.
  static String normalize(String raw) {
    final b = StringBuffer();
    for (final unit in raw.trim().runes) {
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

  static bool isValid(String code) => RegExp(r'^[0-9]{6}$').hasMatch(code);

  /// A random code (leading zeros allowed) that [isUsed] says is free.
  /// Pass `Random.secure()` in the app. Throws after [maxTries] collisions.
  static String generate(Random random, bool Function(String) isUsed,
      {int maxTries = 50}) {
    for (var i = 0; i < maxTries; i++) {
      final code = random.nextInt(1000000).toString().padLeft(length, '0');
      if (!isUsed(code)) return code;
    }
    throw StateError('No free staff code found');
  }
}

/// Roles that exist on the roster.
const rosterRoles = ['staff', 'admin'];

