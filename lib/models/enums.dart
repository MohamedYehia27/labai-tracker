/// Enums shared by the app, with their Firestore keys and English labels.
/// Kept free of Firebase imports so the business rules can be unit tested.
library;

enum ItemCategory { kit, laptop, workstation }

enum ItemStatus { available, borrowed, inReview, broken }

enum LoanStatus { active, inReview, closed, reserved }

extension ItemCategoryX on ItemCategory {
  String get key => switch (this) {
        ItemCategory.kit => 'kit',
        ItemCategory.laptop => 'laptop',
        ItemCategory.workstation => 'workstation',
      };

  String get label => switch (this) {
        ItemCategory.kit => 'Kit',
        ItemCategory.laptop => 'Laptop',
        ItemCategory.workstation => 'Workstation',
      };

  static ItemCategory fromKey(Object? key) => ItemCategory.values.firstWhere(
        (c) => c.key == key,
        orElse: () => ItemCategory.kit,
      );
}

extension ItemStatusX on ItemStatus {
  String get key => switch (this) {
        ItemStatus.available => 'available',
        ItemStatus.borrowed => 'borrowed',
        ItemStatus.inReview => 'in_review',
        ItemStatus.broken => 'broken',
      };

  String get label => switch (this) {
        ItemStatus.available => 'Available',
        ItemStatus.borrowed => 'Borrowed',
        ItemStatus.inReview => 'In review',
        ItemStatus.broken => 'Broken',
      };

  static ItemStatus fromKey(Object? key) => ItemStatus.values.firstWhere(
        (s) => s.key == key,
        orElse: () => ItemStatus.broken,
      );
}

extension LoanStatusX on LoanStatus {
  String get key => switch (this) {
        LoanStatus.active => 'active',
        LoanStatus.inReview => 'in_review',
        LoanStatus.closed => 'closed',
        LoanStatus.reserved => 'reserved',
      };

  String get label => switch (this) {
        LoanStatus.active => 'Active',
        LoanStatus.inReview => 'In staff review',
        LoanStatus.closed => 'Returned',
        LoanStatus.reserved => 'Reserved',
      };

  static LoanStatus fromKey(Object? key) => LoanStatus.values.firstWhere(
        (s) => s.key == key,
        orElse: () => LoanStatus.closed,
      );
}
