import '../models/catalog.dart';
import 'l10n.dart';

/// Translated labels for the app's enums.
extension UnitStatusLabel on UnitStatus {
  String text(AppLocalizations l) => switch (this) {
        UnitStatus.available => l.statusAvailable,
        UnitStatus.loaned => l.statusBorrowed,
        UnitStatus.reserved => l.loanReserved,
        UnitStatus.maintenance => l.statusInReview,
        UnitStatus.inReview => l.statusInReview,
      };
}
