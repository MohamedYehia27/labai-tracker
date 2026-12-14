import 'package:cloud_firestore/cloud_firestore.dart';

/// One entry of the `staffRoster` collection. The document id is the
/// 6-digit login code.
class StaffMember {
  const StaffMember({
    required this.code,
    required this.fullName,
    required this.role,
    required this.active,
    this.createdAt,
    this.createdBy = '',
  });

  final String code;
  final String fullName;

  /// "staff" or "admin".
  final String role;
  final bool active;
  final DateTime? createdAt;
  final String createdBy;

  bool get isAdmin => role == 'admin';

  factory StaffMember.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    return StaffMember(
      code: doc.id,
      fullName: d['fullName'] as String? ?? '',
      role: d['role'] as String? ?? 'staff',
      active: d['active'] as bool? ?? false,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      createdBy: d['createdBy'] as String? ?? '',
    );
  }
}
