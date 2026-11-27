import 'package:dementia_care/data/models/user_role.dart';

/// A free-text note written by a caregiver or doctor.
class Observation {
  const Observation({
    required this.id,
    required this.patientId,
    required this.authorUserId,
    required this.authorName,
    required this.authorRole,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String patientId;
  final String authorUserId;
  final String authorName;
  final UserRole authorRole;
  final String text;
  final DateTime createdAt;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'patientId': patientId,
      'authorUserId': authorUserId,
      'authorName': authorName,
      'authorRole': authorRole.id,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Observation.fromJson(Map<String, Object?> json) {
    return Observation(
      id: json['id']! as String,
      patientId: json['patientId']! as String,
      authorUserId: json['authorUserId']! as String,
      authorName: json['authorName']! as String,
      authorRole: UserRole.fromId(json['authorRole']! as String),
      text: json['text']! as String,
      createdAt: DateTime.parse(json['createdAt']! as String),
    );
  }
}
