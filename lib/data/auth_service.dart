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

  Stream<AppUser?> watchProfile(String uid) => _db
      .collection('users')
      .doc(uid)
      .snapshots()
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

  /// Staff and admin login: the profile is created with the roster code, and
  /// firestore.rules accept it only when `staffRoster/{code}` exists, is
  /// active and has the same role. The role is NOT chosen by the user: it is
  /// read from the roster first by trying `staff`, then `admin`.
  Future<void> saveStaffProfile({
    required String uid,
    required String fullName,
    required String code,
    String? language,
  }) async {
    for (final role in const ['staff', 'admin']) {
      try {
        await _db.collection('users').doc(uid).set({
          'fullName': fullName.trim(),
          'role': role,
          'staffCode': code,
          if (language != null) 'language': language,
          'createdAt': FieldValue.serverTimestamp(),
        });
        return;
      } on FirebaseException catch (e) {
        if (e.code != 'permission-denied') rethrow;
      }
    }
    throw InvalidStaffCodeException();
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
