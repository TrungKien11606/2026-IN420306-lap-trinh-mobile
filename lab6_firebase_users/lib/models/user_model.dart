import 'package:firebase_database/firebase_database.dart';

class UserRole {
  static const String user = 'User';
  static const String admin = 'Admin';
}

class UserStatus {
  static const String active = 'Active';
  static const String blocked = 'Blocked';
}

/// User profile document stored at `/users/{uid}` in Firebase Realtime Database.
class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final String status;
  final String createdAt;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.role = UserRole.user,
    this.status = UserStatus.active,
    required this.createdAt,
  });

  bool get isAdmin => role == UserRole.admin;
  bool get isBlocked => status == UserStatus.blocked;
  bool get isActive => status == UserStatus.active;

  factory UserModel.fromSnapshot(DataSnapshot snapshot) {
    final rawValue = snapshot.value;
    if (rawValue is Map) {
      return UserModel.fromMap(
        snapshot.key ?? '',
        Map<String, dynamic>.from(rawValue),
      );
    }
    return UserModel.fromMap(snapshot.key ?? '', const {});
  }

  factory UserModel.fromMap(String id, Map<String, dynamic> data) {
    return UserModel(
      id: id,
      fullName: (data['fullName'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? '',
      role: (data['role'] as String?) ?? UserRole.user,
      status: (data['status'] as String?) ?? UserStatus.active,
      createdAt: (data['createdAt'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'role': role,
      'status': status,
      'createdAt': createdAt,
    };
  }

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? role,
    String? status,
    String? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get formattedCreatedAt {
    final parsed = DateTime.tryParse(createdAt)?.toLocal();
    if (parsed == null) return createdAt.isEmpty ? '—' : createdAt;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(parsed.day)}/${two(parsed.month)}/${parsed.year} '
        '${two(parsed.hour)}:${two(parsed.minute)}';
  }
}
