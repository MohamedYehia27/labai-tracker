import 'package:cloud_firestore/cloud_firestore.dart';

/// One working shift of a staff member (collection `shifts`). [endAt] is
/// null while the shift is open. Times are set by the server.
class Shift {
  const Shift({
    required this.id,
    required this.uid,
    required this.fullName,
    required this.code,
    required this.startAt,
    this.endAt,
    this.editedBy,
    this.editedByName,
    this.editedAt,
  });

  final String id;
  final String uid;
  final String fullName;

  /// The login code the person used when the shift started. The admin side
  /// uses it to find the roster entry (and so the hourly wage).
  final String code;
  final DateTime startAt;
  final DateTime? endAt;
  final String? editedBy;
  final String? editedByName;
  final DateTime? editedAt;

  bool get isOpen => endAt == null;
  bool get wasEdited => editedBy != null;

  factory Shift.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    DateTime? t(String k) => (d[k] as Timestamp?)?.toDate();
    return Shift(
      id: doc.id,
      uid: d['uid'] as String? ?? '',
      fullName: d['fullName'] as String? ?? '',
      code: d['code'] as String? ?? '',
      // A pending server timestamp is null for a moment: treat it as now.
      startAt: t('startAt') ?? DateTime.now(),
      endAt: t('endAt'),
      editedBy: d['editedBy'] as String?,
      editedByName: d['editedByName'] as String?,
      editedAt: t('editedAt'),
    );
  }
}
