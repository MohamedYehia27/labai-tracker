import 'package:cloud_firestore/cloud_firestore.dart';

/// The signed-in student's profile. Firestore collection `users`.
class AppUser {
  const AppUser({
    required this.uid,
    required this.fullName,
    required this.studentNo,
    this.language,
  });

  final String uid;
  final String fullName;
  final String studentNo;

  /// "en", "ar" or "he"; null for profiles created before languages.
  final String? language;

  String get firstName => fullName.trim().split(' ').first;

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return AppUser(
      uid: doc.id,
      fullName: data['fullName'] as String? ?? '',
      studentNo: data['studentNo'] as String? ?? '',
      language: data['language'] as String?,
    );
  }
}
