import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/shift.dart';

/// Staff working hours (`shifts`). Starting and ending use the SERVER time;
/// firestore.rules refuse any other value. `openShifts/{uid}` exists while a
/// shift is open, so a second one cannot be started.
class ShiftRepository {
  ShiftRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _shifts =>
      _db.collection('shifts');

  /// All the shifts of one person, newest first.
  Stream<List<Shift>> watchMine(String uid) => _shifts
      .where('uid', isEqualTo: uid)
      .snapshots()
      .map((s) => s.docs.map(Shift.fromDoc).toList()
        ..sort((a, b) => b.startAt.compareTo(a.startAt)));

  /// Admin: every shift that started in [from, to).
  Stream<List<Shift>> watchRange(DateTime from, DateTime to) => _shifts
      .where('startAt', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
      .where('startAt', isLessThan: Timestamp.fromDate(to))
      .snapshots()
      .map((s) => s.docs.map(Shift.fromDoc).toList()
        ..sort((a, b) => a.startAt.compareTo(b.startAt)));

  /// Starts a shift: the shift and its "open" marker in one batch.
  Future<void> start(AppUser user, String code) {
    final ref = _shifts.doc();
    final batch = _db.batch();
    batch.set(ref, {
      'uid': user.uid,
      'fullName': user.fullName,
      'code': code,
      'startAt': FieldValue.serverTimestamp(),
      'endAt': null,
      'editedBy': null,
      'editedByName': null,
      'editedAt': null,
      'onBreak': false,
      'breaks': <String, dynamic>{},
    });
    batch.set(_db.collection('openShifts').doc(user.uid), {'shiftId': ref.id});
    return batch.commit();
  }

  /// Starts a break in the person's own open shift, at the server time.
  Future<void> startBreak(Shift shift) => _shifts.doc(shift.id).update({
        'onBreak': true,
        'breaks.${shift.breaks.length}': {
          'start': FieldValue.serverTimestamp(),
          'end': null,
        },
      });

  /// Ends the running break, at the server time.
  Future<void> endBreak(Shift shift) =>
      _shifts.doc(shift.id).update(_closeBreak(shift));

  Map<String, Object?> _closeBreak(Shift shift) => {
        'onBreak': false,
        'breaks.${shift.breaks.length - 1}.end': FieldValue.serverTimestamp(),
      };

  /// Ends the person's own open shift at the server time. A running break
  /// ends at the same moment.
  Future<void> end(Shift shift) {
    final batch = _db.batch();
    batch.update(_shifts.doc(shift.id), {
      'endAt': FieldValue.serverTimestamp(),
      if (shift.onBreak) ..._closeBreak(shift),
    });
    batch.delete(_db.collection('openShifts').doc(shift.uid));
    return batch.commit();
  }

  /// Admin: closes a forgotten shift or corrects the times. Records who and
  /// when. Closing an open shift also removes its marker.
  Future<void> correct({
    required Shift shift,
    required AppUser admin,
    required DateTime startAt,
    required DateTime? endAt,
  }) {
    final batch = _db.batch();
    batch.update(_shifts.doc(shift.id), {
      'startAt': Timestamp.fromDate(startAt),
      'endAt': endAt == null ? null : Timestamp.fromDate(endAt),
      'editedBy': admin.uid,
      'editedByName': admin.fullName,
      'editedAt': FieldValue.serverTimestamp(),
    });
    if (shift.isOpen && endAt != null) {
      batch.delete(_db.collection('openShifts').doc(shift.uid));
    }
    return batch.commit();
  }
}
