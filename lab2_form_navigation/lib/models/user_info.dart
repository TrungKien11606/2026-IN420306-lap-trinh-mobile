enum Gender { male, female }

extension GenderLabel on Gender {
  String get label => this == Gender.male ? 'Nam' : 'Nữ';
}

/// Model representing the validated user information submitted in Lab 2.
class UserInfo {
  final String lastName;
  final String firstName;
  final Gender gender;
  final int age;
  final DateTime birthDate;

  const UserInfo({
    required this.lastName,
    required this.firstName,
    required this.gender,
    required this.age,
    required this.birthDate,
  });

  String get fullName => '$lastName $firstName';

  String get formattedBirthDate {
    final day = birthDate.day.toString().padLeft(2, '0');
    final month = birthDate.month.toString().padLeft(2, '0');
    return '$day/$month/${birthDate.year}';
  }
}
