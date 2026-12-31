import 'package:cloud_firestore/cloud_firestore.dart';

/// F11: one favourite model of a student.
/// Firestore `users/{uid}/favorites/{modelId}`.
class Favorite {
  const Favorite({
    required this.modelId,
    this.notifyWhenAvailable = false,
    this.createdAt,
    this.notifiedAt,
  });

  final String modelId;

  /// True while the student waits to be told the model is available.
  final bool notifyWhenAvailable;
  final DateTime? createdAt;

  /// When the last availability notice was sent.
  final DateTime? notifiedAt;

  factory Favorite.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    DateTime? ts(Object? v) => v is Timestamp ? v.toDate() : null;
    return Favorite(
      modelId: doc.id,
      notifyWhenAvailable: d['notifyWhenAvailable'] as bool? ?? false,
      createdAt: ts(d['createdAt']),
      notifiedAt: ts(d['notifiedAt']),
    );
  }
}
