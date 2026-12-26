/// User entity stored inside the SQLite `Users` table.
class UserModel {
  final String id;
  final String name;
  final String email;
  final int age;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.age,
  });

  /// Converts this model into a map suitable for sqflite insert/update calls.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'age': age,
    };
  }

  /// Creates a [UserModel] from a SQLite row or JSON-compatible map.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      age: (json['age'] as num?)?.toInt() ?? 0,
    );
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    int? age,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      age: age ?? this.age,
    );
  }
}
