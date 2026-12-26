import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:uuid/uuid.dart';

import '../models/user_model.dart';

/// Handles CRUD and real-time streaming operations under `/users/{uid}`.
class UserService {
  UserService._internal();

  static final UserService instance = UserService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _usersRef = FirebaseDatabase.instance.ref('users');
  final Uuid _uuid = const Uuid();

  String? get currentUid => _auth.currentUser?.uid;

  /// Creates the initial Realtime Database record for a newly registered user.
  /// Always defaults `role` to `'User'` and `status` to `'Active'`.
  Future<UserModel> registerUser({
    required String uid,
    required String fullName,
    required String email,
    required String phone,
  }) async {
    final profile = UserModel(
      id: uid.isNotEmpty ? uid : _uuid.v4(),
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      role: UserRole.user,
      status: UserStatus.active,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    await _usersRef.child(profile.id).set(profile.toMap());
    return profile;
  }

  /// Fetches a user record once by [uid]. Returns null if not found.
  Future<UserModel?> getUserById(String uid) async {
    final snapshot = await _usersRef.child(uid).get();
    if (!snapshot.exists || snapshot.value is! Map) {
      return null;
    }
    return UserModel.fromSnapshot(snapshot);
  }

  /// Real-time stream of a single user profile (`/users/{uid}`).
  Stream<UserModel?> getUserStream(String uid) {
    return _usersRef.child(uid).onValue.map((event) {
      final snapshot = event.snapshot;
      if (!snapshot.exists || snapshot.value is! Map) {
        return null;
      }
      return UserModel.fromSnapshot(snapshot);
    });
  }

  /// Real-time stream of all users ordered newest first.
  /// Access requires an Active Admin role per `database.rules.json`.
  Stream<List<UserModel>> getAllUsersStream() {
    return _usersRef.onValue.map((event) {
      final users = event.snapshot.children
          .where((child) => child.value is Map)
          .map(UserModel.fromSnapshot)
          .toList();
      users.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return users;
    });
  }

  /// Updates mutable profile details (`fullName`, `phone`) for [uid].
  Future<void> updateUser({
    required String uid,
    required String fullName,
    required String phone,
  }) {
    return _usersRef.child(uid).update({
      'fullName': fullName.trim(),
      'phone': phone.trim(),
    });
  }

  /// Updates account status (`Active` or `Blocked`) in Realtime Database.
  /// Note: Disabling the Firebase Auth account itself requires Admin SDK
  /// (e.g., Cloud Functions) on a secure backend, never inside the Flutter app.
  Future<void> updateUserStatus(String uid, String status) {
    return _usersRef.child(uid).update({'status': status});
  }

  /// Updates account role (`User` or `Admin`) in Realtime Database.
  Future<void> updateUserRole(String uid, String role) {
    return _usersRef.child(uid).update({'role': role});
  }

  /// Removes the Realtime Database profile record at `/users/{uid}`.
  /// Note: Deleting another user's Firebase Auth account must be done via
  /// backend Cloud Functions / Admin SDK.
  Future<void> deleteUser(String uid) {
    return _usersRef.child(uid).remove();
  }
}
