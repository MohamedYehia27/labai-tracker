import '../models/catalog.dart';
import '../models/enums.dart';
import 'l10n.dart';

/// Translated labels for the app's enums.
extension ItemStatusLabel on ItemStatus {
  String text(AppLocalizations l) => switch (this) {
        ItemStatus.available => l.statusAvailable,
        ItemStatus.borrowed => l.statusBorrowed,
        ItemStatus.inReview => l.statusInReview,
        ItemStatus.broken => l.statusBroken,
      };
}

extension LoanStatusLabel on LoanStatus {
  String text(AppLocalizations l) => switch (this) {
        LoanStatus.active => l.loanActive,
        LoanStatus.inReview => l.loanInReview,
        LoanStatus.closed => l.loanReturned,
        LoanStatus.reserved => l.loanReserved,
      };
}

extension UnitStatusLabel on UnitStatus {
  String text(AppLocalizations l) => switch (this) {
        UnitStatus.available => l.statusAvailable,
        UnitStatus.loaned => l.statusBorrowed,
        UnitStatus.reserved => l.loanReserved,
        UnitStatus.maintenance => l.statusInReview,
      };
}
