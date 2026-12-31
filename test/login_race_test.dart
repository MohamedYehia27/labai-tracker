import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/data/auth_service.dart';

void main() {
  group('a staff profile is used only after the server confirmed it', () {
    test('a pending staff or admin profile waits', () {
      for (final role in ['staff', 'admin']) {
        expect(
            AuthService.isUnconfirmedStaffProfile(
                role: role, hasPendingWrites: true),
            isTrue,
            reason: role);
      }
    });

    test('a confirmed staff or admin profile opens', () {
      for (final role in ['staff', 'admin']) {
        expect(
            AuthService.isUnconfirmedStaffProfile(
                role: role, hasPendingWrites: false),
            isFalse,
            reason: role);
      }
    });

    test('students are never held back, pending or not', () {
      for (final pending in [true, false]) {
        expect(
            AuthService.isUnconfirmedStaffProfile(
                role: 'student', hasPendingWrites: pending),
            isFalse);
      }
      expect(
          AuthService.isUnconfirmedStaffProfile(
              role: null, hasPendingWrites: true),
          isFalse);
    });
  });
}
