import 'package:cloud_firestore/cloud_firestore.dart';

/// The signed-in student's profile. Firestore collection `users`.
class AppUser {
  const AppUser({
    required this.uid,
    required this.fullName,
    required this.studentNo,
    this.language,
    this.role = 'student',
    this.staffCode,
  });

  final String uid;
  final String fullName;
  final String studentNo;

  /// "en", "ar" or "he"; null for profiles created before languages.
  final String? language;

  /// "student", "staff" or "admin". Staff and admin profiles are created
  /// with a login code from `staffRoster` (see firestore.rules).
  final String role;

  /// The roster code this profile was created with (staff and admin only).
  final String? staffCode;

  /// Staff and admins both have the staff permissions.
  bool get isStaff => role == 'staff' || role == 'admin';

  bool get isAdmin => role == 'admin';

  String get firstName => fullName.trim().split(' ').first;

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return AppUser(
      uid: doc.id,
      fullName: data['fullName'] as String? ?? '',
      studentNo: data['studentNo'] as String? ?? '',
      language: data['language'] as String?,
      role: data['role'] as String? ?? 'student',
      staffCode: data['staffCode'] as String?,
    );
  }
}
