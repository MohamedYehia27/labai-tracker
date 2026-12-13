import '../models/enums.dart';
import '../models/item_component.dart';

/// Result of checking a returned kit against its component list.
class ReturnOutcome {
  const ReturnOutcome({required this.missing, required this.charged});

  /// Components the student did not confirm at return.
  final List<String> missing;

  /// Missing components that were not reported within 24 hours (FR-13).
  final List<String> charged;

  bool get complete => missing.isEmpty;
}

/// Why a borrow is refused. The UI turns each reason into a translated message.
enum BorrowBlock { notAvailable, needsApproval, maxLoans }

/// Business rules for borrowing and returning. Pure Dart, no Firebase,
/// so every rule here is covered by unit tests.
class LoanRules {
  LoanRules._();

  /// FR-6: default maximum of active loans per student.
  static const int maxActiveLoans = 3;

  /// FR-13: window for reporting damage that existed at pickup.
  static const Duration damageReportWindow = Duration(hours: 24);

  /// Prefix encoded in printed QR codes, e.g. "LABAI:A-03".
  static const String qrPrefix = 'LABAI:';

  static Duration loanDuration(ItemCategory category) => switch (category) {
        ItemCategory.kit => const Duration(hours: 48),
        ItemCategory.laptop => const Duration(hours: 24),
        ItemCategory.workstation => const Duration(hours: 24),
      };

  static DateTime dueDate(ItemCategory category, DateTime borrowedAt) =>
      borrowedAt.add(loanDuration(category));

  static bool isOverdue(DateTime dueAt, DateTime now) => now.isAfter(dueAt);

  /// Accepts "LABAI:A-03", "a-03 " or "A-03" and returns "A-03".
  static String normalizeCode(String raw) {
    var code = raw.trim().toUpperCase();
    if (code.startsWith(qrPrefix)) code = code.substring(qrPrefix.length);
    return code.trim();
  }

  /// FR-6: returns why a borrow is refused, or null when it is allowed.
  static BorrowBlock? borrowBlock({
    required ItemStatus status,
    required bool needsApproval,
    required int activeLoans,
  }) {
    if (status != ItemStatus.available) return BorrowBlock.notAvailable;
    if (needsApproval) return BorrowBlock.needsApproval;
    if (activeLoans >= maxActiveLoans) return BorrowBlock.maxLoans;
    return null;
  }

  /// English text of [borrowBlock] (for logs and tests; the UI uses ARB texts).
  static String? borrowBlockReason({
    required ItemStatus status,
    required bool needsApproval,
    required int activeLoans,
  }) {
    if (status != ItemStatus.available) {
      return 'This item is not available right now. Its status: ${status.label}.';
    }
    if (needsApproval) {
      return 'This item needs staff approval. Borrowing with approval arrives in '
          'the next sprint, for now please ask the lab staff.';
    }
    if (activeLoans >= maxActiveLoans) {
      return 'You reached the maximum of $maxActiveLoans active loans. '
          'Return an item before borrowing a new one.';
    }
    return null;
  }

  /// FR-13: a damage report is accepted only within 24 hours of pickup.
  static bool canReportDamage(DateTime borrowedAt, DateTime now) =>
      !now.isBefore(borrowedAt) &&
      now.isBefore(borrowedAt.add(damageReportWindow));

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
