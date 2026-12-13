import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/loan_rules.dart';
import '../models/app_user.dart';
import '../models/enums.dart';
import '../models/item.dart';
import '../models/item_component.dart';
import '../models/loan.dart';

/// A rule violation that the UI shows to the student as is.
class LoanException implements Exception {
  LoanException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LoanRepository {
  LoanRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _loans =>
      _db.collection('loans');

  DocumentReference<Map<String, dynamic>> _item(String id) =>
      _db.collection('items').doc(id);

  /// FR-8: all loans of the student, newest first.
  /// Sorted on the client so no composite index is needed.
  Stream<List<Loan>> watchMyLoans(String uid) {
    return _loans.where('userId', isEqualTo: uid).snapshots().map((snapshot) {
      final loans = snapshot.docs.map(Loan.fromDoc).toList()
        ..sort((a, b) => b.borrowedAt.compareTo(a.borrowedAt));
      return loans;
    });
  }

  Future<int> countActive(String uid) async {
    final query = await _loans
        .where('userId', isEqualTo: uid)
        .where('status', isEqualTo: LoanStatus.active.key)
        .get();
    return query.docs.length;
  }

  /// FR-5 and FR-6: creates the loan and marks the item as borrowed in one
  /// transaction, so two students who scan the same item at the same moment
  /// cannot both borrow it (NFR-12).
  Future<Loan> borrow({required Item item, required AppUser user}) async {
    final activeLoans = await countActive(user.uid);
    final reason = LoanRules.borrowBlockReason(
      status: item.status,
      needsApproval: item.needsApproval,
      activeLoans: activeLoans,
    );
    if (reason != null) throw LoanException(reason);

    final loanRef = _loans.doc();
    final now = DateTime.now();
    final dueAt = LoanRules.dueDate(item.category, now);

    await _db.runTransaction((tx) async {
      final snapshot = await tx.get(_item(item.id));
      if (!snapshot.exists) throw LoanException('הפריט לא נמצא במערכת.');
      final fresh = Item.fromDoc(snapshot);
      if (fresh.status != ItemStatus.available) {
        throw LoanException('הפריט מושאל כרגע.');
      }
      tx.set(loanRef, {
        'itemId': item.id,
        'itemCode': item.code,
        'itemName': item.name,
        'category': item.category.key,
        'userId': user.uid,
        'userName': user.fullName,
        'status': LoanStatus.active.key,
        'borrowedAt': Timestamp.fromDate(now),
        'dueAt': Timestamp.fromDate(dueAt),
        'returnedAt': null,
        'missingComponents': <String>[],
        'chargedComponents': <String>[],
      });
      tx.update(_item(item.id), {
        'status': ItemStatus.borrowed.key,
        'currentLoanId': loanRef.id,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });

    return Loan(
      id: loanRef.id,
      itemId: item.id,
      itemCode: item.code,
      itemName: item.name,
      category: item.category,
      userId: user.uid,
      userName: user.fullName,
      status: LoanStatus.active,
      borrowedAt: now,
      dueAt: dueAt,
    );
  }

  /// Return with a component checklist. A complete kit closes the loan and
  /// frees the item. Anything missing sends the loan and the item to staff
  /// review (FR-12); components reported within 24 hours are not charged.
  Future<ReturnOutcome> returnItem({
    required Loan loan,
    required List<ItemComponent> expected,
    required Set<String> confirmed,
    required Set<String> reportedPreExisting,
  }) async {
    final outcome = LoanRules.evaluateReturn(
      expected: expected,
      confirmed: confirmed,
      reportedPreExisting: reportedPreExisting,
    );
    final loanRef = _loans.doc(loan.id);

    await _db.runTransaction((tx) async {
      final snapshot = await tx.get(loanRef);
      if (!snapshot.exists) throw LoanException('ההשאלה לא נמצאה.');
      if (!Loan.fromDoc(snapshot).isActive) {
        throw LoanException('ההשאלה הזו כבר הוחזרה.');
      }
      tx.update(loanRef, {
        'status':
            (outcome.complete ? LoanStatus.closed : LoanStatus.inReview).key,
        'returnedAt': Timestamp.now(),
        'missingComponents': outcome.missing,
        'chargedComponents': outcome.charged,
      });
      tx.update(_item(loan.itemId), {
        'status':
            (outcome.complete ? ItemStatus.available : ItemStatus.inReview).key,
        'currentLoanId': outcome.complete ? null : loan.id,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });

    return outcome;
  }
}
