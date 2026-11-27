/// A person receiving care.
///
/// The primary caregiver and doctor names are display-only denormalisations
/// for the demo build. Remote data will resolve them from assignment documents
/// rather than trusting a field on the patient record.
class Patient {
  const Patient({
    required this.id,
    required this.name,
    required this.dateOfBirth,
    this.avatarAssetPath,
    this.primaryCaregiverName,
    this.primaryDoctorName,
  });

  final String id;
  final String name;
  final DateTime dateOfBirth;
  final String? avatarAssetPath;
  final String? primaryCaregiverName;
  final String? primaryDoctorName;

  int ageAt(DateTime now) {
    int age = now.year - dateOfBirth.year;
    final bool beforeBirthday =
        now.month < dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day);
    if (beforeBirthday) {
      age -= 1;
    }
    return age < 0 ? 0 : age;
  }

  Patient copyWith({
    String? name,
    DateTime? dateOfBirth,
    String? avatarAssetPath,
    String? primaryCaregiverName,
    String? primaryDoctorName,
  }) {
    return Patient(
      id: id,
      name: name ?? this.name,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      avatarAssetPath: avatarAssetPath ?? this.avatarAssetPath,
      primaryCaregiverName: primaryCaregiverName ?? this.primaryCaregiverName,
      primaryDoctorName: primaryDoctorName ?? this.primaryDoctorName,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'avatarAssetPath': avatarAssetPath,
      'primaryCaregiverName': primaryCaregiverName,
      'primaryDoctorName': primaryDoctorName,
    };
  }

  factory Patient.fromJson(Map<String, Object?> json) {
    return Patient(
      id: json['id']! as String,
      name: json['name']! as String,
      dateOfBirth: DateTime.parse(json['dateOfBirth']! as String),
      avatarAssetPath: json['avatarAssetPath'] as String?,
      primaryCaregiverName: json['primaryCaregiverName'] as String?,
      primaryDoctorName: json['primaryDoctorName'] as String?,
    );
  }
}
