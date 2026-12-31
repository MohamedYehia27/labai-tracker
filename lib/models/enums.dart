/// Enums shared by the app, with their Firestore keys.
/// Kept free of Firebase imports so the business rules can be unit tested.
library;

/// Life of a booking (F4 to F6). Firestore collection `reservations`.
enum ReservationStatus { reserved, active, returned, cancelled, expired }

extension ReservationStatusX on ReservationStatus {
  String get key => name;

  /// A booking that still counts towards the 3-open limit (F4-6).
  bool get isOpen =>
      this == ReservationStatus.reserved || this == ReservationStatus.active;

  static ReservationStatus fromKey(Object? key) =>
      ReservationStatus.values.firstWhere(
        (s) => s.name == key,
        orElse: () => ReservationStatus.expired,
      );
}
