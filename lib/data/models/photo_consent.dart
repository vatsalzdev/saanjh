/// Recorded consent for a family photo.
///
/// A photo may only be stored when both confirmations are true: the patient
/// (where able) or their legal guardian agreed, and the person pictured agreed.
class PhotoConsent {
  const PhotoConsent({
    required this.recordedAt,
    required this.recordedByName,
    required this.patientOrGuardianConfirmed,
    required this.personPicturedConfirmed,
  });

  final DateTime recordedAt;
  final String recordedByName;
  final bool patientOrGuardianConfirmed;
  final bool personPicturedConfirmed;

  bool get isValid =>
      patientOrGuardianConfirmed && personPicturedConfirmed;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'recordedAt': recordedAt.toIso8601String(),
      'recordedByName': recordedByName,
      'patientOrGuardianConfirmed': patientOrGuardianConfirmed,
      'personPicturedConfirmed': personPicturedConfirmed,
    };
  }

  factory PhotoConsent.fromJson(Map<String, Object?> json) {
    return PhotoConsent(
      recordedAt: DateTime.parse(json['recordedAt']! as String),
      recordedByName: json['recordedByName']! as String,
      patientOrGuardianConfirmed:
          json['patientOrGuardianConfirmed']! as bool,
      personPicturedConfirmed: json['personPicturedConfirmed']! as bool,
    );
  }
}
