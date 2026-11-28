import 'package:dementia_care/data/models/user_gender.dart';

/// The one local profile for this device.
///
/// No last name, phone, email, location, diagnosis or clinical record is stored.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int age;
  final UserGender gender;
  final DateTime createdAt;

  UserProfile copyWith({
    String? name,
    int? age,
    UserGender? gender,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      createdAt: createdAt,
    );
  }
}
