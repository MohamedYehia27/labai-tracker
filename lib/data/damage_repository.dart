import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/loan_rules.dart';
import '../models/reservation.dart';
import 'reservation_repository.dart';

/// FR-13: reports of damage or missing components found right after pickup.
/// Firestore collection `damageReports`.
class DamageRepository {
  DamageRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _reports =>
      _db.collection('damageReports');

  /// Component names the student reported for this reservation.
  Future<Set<String>> reportedComponents({
    required String reservationId,
    String? uid,
  }) async {
    Query<Map<String, dynamic>> query =
        _reports.where('reservationId', isEqualTo: reservationId);
    if (uid != null) query = query.where('userId', isEqualTo: uid);
    final result = await query.get();
    return result.docs
        .map((d) => d.data()['componentName'] as String? ?? '')
        .toSet();
  }

  Future<void> report({
    required Reservation reservation,
    required String componentName,
    required String description,
  }) async {
    final handedOverAt = reservation.handedOverAt;
    if (handedOverAt == null ||
        !LoanRules.canReportDamage(handedOverAt, DateTime.now())) {
      throw ReservationException(ReservationError.reportWindowClosed);
    }
    final existing = await reportedComponents(
        reservationId: reservation.id, uid: reservation.userId);
    if (existing.contains(componentName)) {
      throw ReservationException(ReservationError.alreadyReported);
    }
    await _reports.add({
      'reservationId': reservation.id,
      'unitId': reservation.unitId,
      'userId': reservation.userId,
      'componentName': componentName,
      'description': description.trim(),
      'kind': 'pre_existing',
      'reportedAt': FieldValue.serverTimestamp(),
    });
  }
}
