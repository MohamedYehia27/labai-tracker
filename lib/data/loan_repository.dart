import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/loan_rules.dart';
import '../models/app_user.dart';
import '../models/catalog.dart';
import '../models/enums.dart';
import '../models/item.dart';
import '../models/item_component.dart';
import '../models/loan.dart';

/// Rule violations the UI shows to the student, in the chosen language.
enum LoanError {
  itemNotFound,
  itemOnLoan,
  loanNotFound,
  loanReturned,
  reportWindowClosed,
  alreadyReported,
  notAvailable,
  needsApproval,
  maxLoans,
}

class LoanException implements Exception {
  LoanException(this.error, {this.status, this.message = ''});

  final LoanError error;

  /// Item status, for [LoanError.notAvailable].
  final ItemStatus? status;

  /// English text, for logs only.
  final String message;

  @override
  String toString() => message.isEmpty ? error.name : message;
}

class LoanRepository {
  LoanRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _loans =>
      _db.collection('loans');

  DocumentReference<Map<String, dynamic>> _item(String id) =>
      _db.collection('items').doc(id);

  DocumentReference<Map<String, dynamic>> _unit(String id) =>
      _db.collection('units').doc(id);

  /// The catalog keeps a `units` document for items that are also in the
  /// catalog (same code). Keeps availability counts live. Best effort: if the
  /// unit cannot be read (not seeded, or rules not updated) it is skipped.
  Future<bool> _hasUnit(String id) async {
    try {
      return (await _unit(id).get()).exists;
    } catch (_) {
      return false;
    }
  }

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
    final block = LoanRules.borrowBlock(
      status: item.status,
      needsApproval: item.needsApproval,
      activeLoans: activeLoans,
    );
    if (block != null) {
      throw LoanException(
        switch (block) {
          BorrowBlock.notAvailable => LoanError.notAvailable,
          BorrowBlock.needsApproval => LoanError.needsApproval,
          BorrowBlock.maxLoans => LoanError.maxLoans,
        },
        status: item.status,
      );
    }

    final loanRef = _loans.doc();
    final syncUnit = await _hasUnit(item.id);
    final now = DateTime.now();
    final dueAt = LoanRules.dueDate(item.category, now);

    await _db.runTransaction((tx) async {
      final snapshot = await tx.get(_item(item.id));
      if (!snapshot.exists) throw LoanException(LoanError.itemNotFound);
      final fresh = Item.fromDoc(snapshot);
      if (fresh.status != ItemStatus.available) {
        throw LoanException(LoanError.itemOnLoan);
      }
      tx.set(loanRef, {
        'itemId': item.id,
        'itemCode': item.code,
        'itemName': item.name,
        if (!item.nameI18n.isEmpty) 'itemNameI18n': item.nameI18n.toMap(),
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
      if (syncUnit) {
        tx.update(_unit(item.id), {
          'status': UnitStatus.loaned.key,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });

    return Loan(
      id: loanRef.id,
      itemId: item.id,
      itemCode: item.code,
      itemName: item.name,
      itemNameI18n: item.nameI18n,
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
    final syncUnit = await _hasUnit(loan.itemId);

    await _db.runTransaction((tx) async {
      final snapshot = await tx.get(loanRef);
      if (!snapshot.exists) throw LoanException(LoanError.loanNotFound);
      if (!Loan.fromDoc(snapshot).isActive) {
        throw LoanException(LoanError.loanReturned);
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
      if (syncUnit) {
        tx.update(_unit(loan.itemId), {
          'status': (outcome.complete
                  ? UnitStatus.available
                  : UnitStatus.maintenance)
              .key,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });

    return outcome;
  }
}
