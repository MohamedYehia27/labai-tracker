import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/loan_rules.dart';
import '../models/loan.dart';
import 'loan_repository.dart';

/// FR-13: reports of damage or missing components found right after pickup.
/// Firestore collection `damageReports`.
class DamageRepository {
  DamageRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _reports =>
      _db.collection('damageReports');

  /// Component names already reported for this loan.
  Stream<Set<String>> watchReportedComponents({
    required String uid,
    required String loanId,
  }) {
    return _reports
        .where('userId', isEqualTo: uid)
        .where('loanId', isEqualTo: loanId)
        .snapshots()
        .map((s) => s.docs
            .map((d) => d.data()['componentName'] as String? ?? '')
            .toSet());
  }

  Future<Set<String>> reportedComponents({
    required String uid,
    required String loanId,
  }) async {
    final query = await _reports
        .where('userId', isEqualTo: uid)
        .where('loanId', isEqualTo: loanId)
        .get();
    return query.docs
        .map((d) => d.data()['componentName'] as String? ?? '')
        .toSet();
  }

  Future<void> report({
    required Loan loan,
    required String componentName,
    required String description,
  }) async {
    if (!LoanRules.canReportDamage(loan.borrowedAt, DateTime.now())) {
      throw LoanException(
        'The 24-hour reporting window has closed. Please contact the lab staff.',
      );
    }
    final existing =
        await reportedComponents(uid: loan.userId, loanId: loan.id);
    if (existing.contains(componentName)) {
      throw LoanException('A report for this component was already sent for this loan.');
    }
    await _reports.add({
      'loanId': loan.id,
      'itemId': loan.itemId,
      'itemCode': loan.itemCode,
      'userId': loan.userId,
      'componentName': componentName,
      'description': description.trim(),
      'kind': 'pre_existing',
      'reportedAt': FieldValue.serverTimestamp(),
    });
  }
}
