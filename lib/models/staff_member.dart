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
    this.hourlyWage,
    this.removed = false,
    this.removedAt,
    String? memberId,
  }) : memberId = memberId ?? code;

  final String code;
  final String fullName;

  /// "staff" or "admin".
  final String role;
  final bool active;
  final DateTime? createdAt;
  final String createdBy;

  /// Hourly wage in shekels (admins only can read it), or null if not set.
  final double? hourlyWage;

  /// Removed by an admin: the entry stays (its shifts and wage are needed for
  /// the payroll) but the person is gone from the staff list and cannot sign in.
  final bool removed;
  final DateTime? removedAt;

  /// Stays the same when the person gets a new login code.
  final String memberId;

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
      hourlyWage: (d['hourlyWage'] as num?)?.toDouble(),
      removed: d['removed'] as bool? ?? false,
      removedAt: (d['removedAt'] as Timestamp?)?.toDate(),
      memberId: d['memberId'] as String?,
    );
  }
}
