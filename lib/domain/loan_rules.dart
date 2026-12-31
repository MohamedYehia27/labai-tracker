import '../models/item_component.dart';

/// Result of checking a returned kit against its component list.
class ReturnOutcome {
  const ReturnOutcome({required this.missing, required this.charged});

  /// Components the staff member did not confirm at return.
  final List<String> missing;

  /// Missing components that were not reported within 24 hours (FR-13).
  final List<String> charged;

  bool get complete => missing.isEmpty;
}

/// Rules for the device sticker, the damage window and the return checklist
/// (kept from F3, now used by the staff return screen). Pure Dart.
class LoanRules {
  LoanRules._();

  /// FR-13: window for reporting damage that existed at pickup.
  static const Duration damageReportWindow = Duration(hours: 24);

  /// Prefix encoded in printed device stickers, e.g. "LABAI:A-03".
  static const String qrPrefix = 'LABAI:';

  /// Accepts "LABAI:A-03", "a-03 " or "A-03" and returns "A-03".
  static String normalizeCode(String raw) {
    var code = raw.trim().toUpperCase();
    if (code.startsWith(qrPrefix)) code = code.substring(qrPrefix.length);
    return code.trim();
  }

  /// The id in [ids] that [raw] stands for, spelled as stored, or null.
  /// Case and the `LABAI:` prefix do not matter.
  static String? matchUnitId(String raw, Iterable<String> ids) {
    final code = normalizeCode(raw);
    for (final id in ids) {
      if (id.toUpperCase() == code) return id;
    }
    return null;
  }

  /// FR-13: a damage report is accepted only within 24 hours of pickup.
  static bool canReportDamage(DateTime handedOverAt, DateTime now) =>
      !now.isBefore(handedOverAt) &&
      now.isBefore(handedOverAt.add(damageReportWindow));

  /// Compares the confirmed components with the expected list.
  /// Components reported as pre-existing damage are not charged.
  static ReturnOutcome evaluateReturn({
    required List<ItemComponent> expected,
    required Set<String> confirmed,
    Set<String> reportedPreExisting = const {},
  }) {
    final missing = expected
        .map((c) => c.name)
        .where((name) => !confirmed.contains(name))
        .toList();
    final charged =
        missing.where((name) => !reportedPreExisting.contains(name)).toList();
    return ReturnOutcome(missing: missing, charged: charged);
  }
}
