import 'package:firebase_auth/firebase_auth.dart';

import 'user_service.dart';

/// Exception thrown by [AuthService] containing a clear Vietnamese message.
class AuthFailure implements Exception {
  final String message;

  const AuthFailure(this.message);

  @override
  String toString() => message;
}

/// Converts FirebaseAuth error codes into friendly Vietnamese messages.
String mapFirebaseAuthError(String code) {
  switch (code) {
    case 'weak-password':
      return 'Mật khẩu quá yếu. Vui lòng nhập tối thiểu 6 ký tự.';
    case 'email-already-in-use':
      return 'Email này đã được đăng ký trước đó.';
    case 'user-not-found':
      return 'Không tìm thấy tài khoản với email này.';
    case 'wrong-password':
      return 'Mật khẩu không chính xác.';
    case 'invalid-credential':
    case 'INVALID_LOGIN_CREDENTIALS':
      return 'Email hoặc mật khẩu không chính xác.';
    case 'invalid-email':
      return 'Định dạng email không hợp lệ.';
    case 'user-disabled':
      return 'Tài khoản này đã bị vô hiệu hóa trên hệ thống xác thực.';
    case 'too-many-requests':
      return 'Quá nhiều lần thử. Vui lòng chờ một lát rồi thử lại.';
    case 'network-request-failed':
      return 'Lỗi mạng. Vui lòng kiểm tra kết nối Internet.';
    case 'requires-recent-login':
      return 'Phiên đăng nhập đã cũ. Vui lòng đăng nhập lại để tiếp tục.';
    case 'operation-not-allowed':
      return 'Chức năng Email/Password chưa được bật trên Firebase Console.';
    default:
      return 'Lỗi xác thực ($code).';
  }
}

/// Service wrapping Firebase Authentication Email/Password workflows.
class AuthService {
  AuthService._internal();

  static final AuthService instance = AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserService _userService = UserService.instance;

  User? get currentUser => _auth.currentUser;

  /// Keeps session synchronized across app restarts.
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// Registers a new account in Firebase Auth and creates `/users/{uid}`.
  Future<UserCredential> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    return _runSafely(() async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Không thể khởi tạo tài khoản người dùng.');
      }

      await user.updateDisplayName(fullName.trim());
      await _userService.registerUser(
        uid: user.uid,
        fullName: fullName,
        email: email,
        phone: phone,
      );
      return credential;
    });
  }

  /// Signs in with email/password and verifies RTDB status is not `Blocked`.
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return _runSafely(() async {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        final profile = await _userService.getUserById(user.uid);
        if (profile != null && profile.isBlocked) {
          await _auth.signOut();
          throw const AuthFailure(
            'Tài khoản của bạn đã bị khóa (Status: Blocked). '
            'Vui lòng liên hệ quản trị viên.',
          );
        }
      }
      return credential;
    });
  }

  /// Signs out the current user from Firebase Authentication.
  Future<void> signOut() async {
    await _runSafely(() => _auth.signOut());
  }

  /// Sends a password reset email.
  Future<void> resetPassword(String email) async {
    await _runSafely(
      () => _auth.sendPasswordResetEmail(email: email.trim()),
    );
  }

  /// Updates the display name in Firebase Auth and optionally syncs RTDB.
  Future<void> updateDisplayName(String displayName, {String? phone}) async {
    await _runSafely(() async {
      final user = _requireCurrentUser();
      final trimmedName = displayName.trim();
      await user.updateDisplayName(trimmedName);
      if (phone != null) {
        await _userService.updateUser(
          uid: user.uid,
          fullName: trimmedName,
          phone: phone,
        );
      }
    });
  }

  /// Re-authenticates the user with [currentPassword] and updates to [newPassword].
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _runSafely(() async {
      final user = _requireCurrentUser();
      final email = user.email;
      if (email == null || email.isEmpty) {
        throw const AuthFailure('Không tìm thấy email của tài khoản hiện tại.');
      }

      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    });
  }

  User _requireCurrentUser() {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('Bạn chưa đăng nhập.');
    }
    return user;
  }

  Future<T> _runSafely<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on AuthFailure {
      rethrow;
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(mapFirebaseAuthError(error.code));
    } on FirebaseException catch (error) {
      throw AuthFailure('Lỗi Firebase: ${error.message ?? error.code}');
    } catch (error) {
      throw AuthFailure('Đã xảy ra lỗi không xác định: $error');
    }
  }
}
