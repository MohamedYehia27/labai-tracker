import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/staff_code.dart';
import '../models/app_user.dart';
import '../models/staff_member.dart';

/// The admin's view of `staffRoster` (firestore.rules: admins only).
/// Codes are random, unique, and never deleted: a member is disabled with
/// `active = false`.
class StaffRosterRepository {
  StaffRosterRepository({FirebaseFirestore? db, Random? random})
      : _db = db ?? FirebaseFirestore.instance,
        _random = random ?? Random.secure();

  final FirebaseFirestore _db;
  final Random _random;

  CollectionReference<Map<String, dynamic>> get _roster =>
      _db.collection('staffRoster');

  /// Everybody on the roster, newest first.
  Stream<List<StaffMember>> watchAll() => _roster.snapshots().map((s) {
        final list = s.docs.map(StaffMember.fromDoc).toList()
          ..sort((a, b) => (b.createdAt ?? DateTime(0))
              .compareTo(a.createdAt ?? DateTime(0)));
        return list;
      });

  /// Creates a roster entry with a new unused random code and returns the
  /// code. The caller shows it once; it is not stored anywhere else.
  Future<String> add({
    required String fullName,
    required String role,
    required String adminUid,
    double? hourlyWage,
  }) async {
    for (var attempt = 0; attempt < 20; attempt++) {
      final code = StaffCode.generate(_random, (_) => false);
      final ref = _roster.doc(code);
      final created = await _db.runTransaction<bool>((tx) async {
        if ((await tx.get(ref)).exists) return false;
        tx.set(ref, {
          'fullName': fullName.trim(),
          'role': role,
          'active': true,
          'createdAt': FieldValue.serverTimestamp(),
          'createdBy': adminUid,
          if (hourlyWage != null) 'hourlyWage': hourlyWage,
          // The first code is the person's id for ever (hours and pay).
          'memberId': code,
        });
        return true;
      });
      if (created) return code;
    }
    throw StateError('Could not find a free code');
  }

  /// Removes a person: every roster entry of theirs (all their codes) is
  /// disabled and marked removed, with who and when. Nothing is deleted: their
  /// shifts and wage stay for the payroll. A shift they left open is closed at
  /// the same server time, stamped as closed by [admin] (like any correction),
  /// and its "open" marker goes. All in one transaction.
  Future<void> remove({
    required Iterable<StaffMember> entries,
    required AppUser admin,
  }) async {
    final todo = entries.where((m) => !m.removed).toList();
    final codes = todo.map((m) => m.code).toSet();
    final shifts = _db.collection('shifts');
    final open = (await shifts.where('endAt', isNull: true).get())
        .docs
        .where((d) => codes.contains(d.data()['code']))
        .map((d) => d.reference)
        .toList();
    await _db.runTransaction((tx) async {
      // Read again: the person may have ended the shift meanwhile.
      final stillOpen = <DocumentSnapshot<Map<String, dynamic>>>[];
      for (final ref in open) {
        final snap = await tx.get(ref);
        if (snap.exists && snap.data()!['endAt'] == null) stillOpen.add(snap);
      }
      for (final m in todo) {
        tx.update(_roster.doc(m.code), {
          'active': false,
          'removed': true,
          'removedAt': FieldValue.serverTimestamp(),
          'removedBy': admin.uid,
        });
      }
      for (final snap in stillOpen) {
        final d = snap.data()!;
        tx.update(snap.reference, {
          'endAt': FieldValue.serverTimestamp(),
          'editedBy': admin.uid,
          'editedByName': admin.fullName,
          'editedAt': FieldValue.serverTimestamp(),
        });
        tx.delete(_db.collection('openShifts').doc(d['uid'] as String));
      }
    });
  }

  /// Sets the hourly wage (shekels); admins only.
  Future<void> setHourlyWage(String code, double wage) =>
      _roster.doc(code).update({'hourlyWage': wage});

  /// A new code for the same person: a new document is created and the old
  /// one is disabled, in one batch. Returns the new code.
  Future<String> regenerate({
    required StaffMember member,
    required String adminUid,
  }) async {
    for (var attempt = 0; attempt < 20; attempt++) {
      final code = StaffCode.generate(_random, (_) => false);
      final newRef = _roster.doc(code);
      final done = await _db.runTransaction<bool>((tx) async {
        if ((await tx.get(newRef)).exists) return false;
        tx.set(newRef, {
          'fullName': member.fullName,
          'role': member.role,
          'active': true,
          'createdAt': FieldValue.serverTimestamp(),
          'createdBy': adminUid,
          if (member.hourlyWage != null) 'hourlyWage': member.hourlyWage,
          'memberId': member.memberId,
        });
        tx.update(_roster.doc(member.code), {'active': false});
        return true;
      });
      if (done) return code;
    }
    throw StateError('Could not find a free code');
  }
}
