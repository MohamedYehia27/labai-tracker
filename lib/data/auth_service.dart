import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

/// Wrong or disabled staff login code (the rules refused the profile).
class InvalidStaffCodeException implements Exception {
  @override
  String toString() => 'invalid staff code';
}

/// Sprint 01 sign-in: anonymous Firebase Auth plus a short profile
/// (full name and student number). Login with a college account is FR-1,
/// planned for the next sprint.
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  String? get uid => _auth.currentUser?.uid;

  Future<String> ensureSignedIn() async {
    final current = _auth.currentUser;
    if (current != null) return current.uid;
    final credential = await _auth.signInAnonymously();
    return credential.user!.uid;
  }

  /// A staff or admin profile that only exists as a local, not yet confirmed
  /// write. The login batch (profile + private code) is checked by the rules
  /// on the server; until it is confirmed, every staff-only read is refused,
  /// so the staff screens must not open yet.
  static bool isUnconfirmedStaffProfile(
          {required String? role, required bool hasPendingWrites}) =>
      hasPendingWrites && (role == 'staff' || role == 'admin');

  Stream<AppUser?> watchProfile(String uid) => _db
      .collection('users')
      .doc(uid)
      .snapshots(includeMetadataChanges: true)
      .where((doc) => !isUnconfirmedStaffProfile(
          role: doc.data()?['role'] as String?,
          hasPendingWrites: doc.metadata.hasPendingWrites))
      .map((doc) {
        // A doc that only holds `language` is not a finished profile.
        final named = (doc.data()?['fullName'] as String? ?? '').isNotEmpty;
        return doc.exists && named ? AppUser.fromDoc(doc) : null;
      });

  Future<void> saveProfile({
    required String uid,
    required String fullName,
    required String studentNo,
    String? language,
  }) {
    return _db.collection('users').doc(uid).set({
      'fullName': fullName.trim(),
      'studentNo': studentNo.trim(),
      'role': 'student',
      if (language != null) 'language': language,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Staff or admin login for the role the person chose ([role] is `staff`
  /// or `admin`). The profile and the private login code
  /// (`users/{uid}/private/auth`, readable only by this user) are written in
  /// ONE batch; firestore.rules accept them only when `staffRoster/{code}`
  /// exists, is active and has exactly this role. A code of the other role is
  /// refused like any wrong code, so nobody is signed in with a role they
  /// did not choose.
  Future<void> saveStaffProfile({
    required String uid,
    required String fullName,
    required String code,
    required String role,
    String? language,
  }) async {
    try {
      final user = _db.collection('users').doc(uid);
      final batch = _db.batch();
      batch.set(user, {
        'fullName': fullName.trim(),
        'role': role,
        if (language != null) 'language': language,
        'createdAt': FieldValue.serverTimestamp(),
      });
      batch.set(user.collection('private').doc('auth'), {'code': code});
      await batch.commit();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw InvalidStaffCodeException();
      rethrow;
    }
  }

  /// The signed-in staff member's own login code (only the owner can read
  /// it). Used to stop an admin from disabling their own entry.
  Future<String?> ownStaffCode(String uid) async {
    try {
      final doc = await _db
          .collection('users')
          .doc(uid)
          .collection('private')
          .doc('auth')
          .get();
      return doc.data()?['code'] as String?;
    } catch (_) {
      return null;
    }
  }

  /// Does this account still have the staff permissions? A staff or admin
  /// whose roster entry was disabled or removed (or whose private login code
  /// is missing, as in very old accounts) is refused by the rules. The probe is
  /// a read of the person's own `openShifts` marker, which the rules allow only
  /// to active staff and admins. Offline or any other error counts as "yes",
  /// so a bad connection never signs anybody out.
  ///
  /// A refusal is tried again a few times ([attempts], [retryDelay] apart)
  /// before it counts: a profile written a moment ago may not be on the
  /// server yet.
  Future<bool> hasStaffAccess(String uid,
      {int attempts = 3,
      Duration retryDelay = const Duration(seconds: 2)}) async {
    for (var i = 0; i < attempts; i++) {
      try {
        await _db.collection('openShifts').doc(uid).get();
        return true;
      } on FirebaseException catch (e) {
        if (e.code != 'permission-denied') return true;
      } catch (_) {
        return true;
      }
      if (i < attempts - 1) await Future<void>.delayed(retryDelay);
    }
    return false;
  }

  /// Signs out. The next start signs in as a new anonymous user.
  Future<void> signOut() => _auth.signOut();

  /// Stores the chosen app language on the profile (creates the doc if needed).
  Future<void> saveLanguage(String uid, String language) {
    return _db
        .collection('users')
        .doc(uid)
        .set({'language': language}, SetOptions(merge: true));
  }
}
