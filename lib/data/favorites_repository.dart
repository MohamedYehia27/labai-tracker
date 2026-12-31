import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/favorite.dart';

/// F11: the student's favourites in Firestore,
/// `users/{uid}/favorites/{modelId}`. Only the student reads and writes them
/// (firestore.rules).
class FavoritesRepository {
  FavoritesRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('favorites');

  /// Live list of the student's favourites.
  Stream<List<Favorite>> watch(String uid) => _col(uid)
      .snapshots()
      .map((s) => s.docs.map(Favorite.fromDoc).toList());

  Future<void> add(String uid, String modelId, {required bool notify}) =>
      _col(uid).doc(modelId).set({
        'notifyWhenAvailable': notify,
        'createdAt': FieldValue.serverTimestamp(),
        'notifiedAt': null,
      });

  Future<void> remove(String uid, String modelId) =>
      _col(uid).doc(modelId).delete();

  /// Switches the alert on or off by hand (F11-3, F11-7).
  Future<void> setNotify(String uid, String modelId, bool on) =>
      _col(uid).doc(modelId).update({
        'notifyWhenAvailable': on,
        if (on) 'notifiedAt': null,
      });

  /// F11-5: after the notice the alert is off and the time is kept.
  Future<void> markNotified(String uid, String modelId) =>
      _col(uid).doc(modelId).update({
        'notifyWhenAvailable': false,
        'notifiedAt': FieldValue.serverTimestamp(),
      });
}
