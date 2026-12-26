import 'package:flutter_test/flutter_test.dart';
import 'package:lab6_firebase_users/models/user_model.dart';
import 'package:lab6_firebase_users/services/auth_service.dart';
import 'package:lab6_firebase_users/utils/validators.dart';

void main() {
  group('UserModel', () {
    test('defaults role to User and status to Active', () {
      const user = UserModel(
        id: 'uid-1',
        fullName: 'Trung Kiên',
        email: 'trungkien@example.com',
        phone: '0901234567',
        createdAt: '2026-12-26T03:00:00.000Z',
      );
      expect(user.role, UserRole.user);
      expect(user.status, UserStatus.active);
      expect(user.isAdmin, isFalse);
      expect(user.isBlocked, isFalse);

      final roundTrip = UserModel.fromMap('uid-1', user.toMap());
      expect(roundTrip.fullName, user.fullName);
      expect(roundTrip.email, user.email);
      expect(roundTrip.phone, user.phone);
      expect(roundTrip.role, UserRole.user);
      expect(roundTrip.status, UserStatus.active);
    });

    test('fromMap falls back to safe defaults when fields are absent', () {
      final user = UserModel.fromMap('uid-2', {'email': 'a@b.com'});
      expect(user.role, UserRole.user);
      expect(user.status, UserStatus.active);
      expect(user.fullName, isEmpty);
    });
  });

  group('Auth error mapping', () {
    test('maps required Firebase Auth error codes to Vietnamese messages', () {
      expect(mapFirebaseAuthError('weak-password'), contains('quá yếu'));
      expect(
        mapFirebaseAuthError('email-already-in-use'),
        contains('đã được đăng ký'),
      );
      expect(
        mapFirebaseAuthError('user-not-found'),
        contains('Không tìm thấy'),
      );
      expect(
        mapFirebaseAuthError('wrong-password'),
        contains('không chính xác'),
      );
    });
  });

  group('Validators', () {
    test('validates email, phone, and password rules', () {
      expect(validateEmail('bad'), isNotNull);
      expect(validateEmail('ok@example.com'), isNull);
      expect(validatePhone('12345'), isNotNull);
      expect(validatePhone('0901234567'), isNull);
      expect(validatePassword('123'), isNotNull);
      expect(validatePassword('123456'), isNull);
    });
  });
}
