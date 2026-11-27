import 'package:dementia_care/data/models/photo_consent.dart';
import 'package:dementia_care/data/models/relationship.dart';

/// A family member shown in the Who Is This? game.
///
/// Hidden members stay in the caregiver's list but are never selected for a
/// game. A photo requires a valid [PhotoConsent] record.
class FamilyMember {
  const FamilyMember({
    required this.id,
    required this.patientId,
    required this.name,
    required this.relationship,
    this.photoAssetPath,
    this.photoStoragePath,
    this.isActive = true,
    this.consent,
  });

  final String id;
  final String patientId;

  /// The name exactly as the caregiver typed it. Never translated.
  final String name;
  final Relationship relationship;

  /// Bundled demo asset, if this is a sample member.
  final String? photoAssetPath;

  /// Local file path or future Storage path for a caregiver-supplied photo.
  final String? photoStoragePath;
  final bool isActive;
  final PhotoConsent? consent;

  bool get hasPhoto => photoAssetPath != null || photoStoragePath != null;

  bool get canShowPhoto {
    final bool hasValidConsent = consent?.isValid ?? false;
    return hasPhoto && hasValidConsent;
  }

  FamilyMember copyWith({
    String? name,
    Relationship? relationship,
    String? photoAssetPath,
    String? photoStoragePath,
    bool? isActive,
    PhotoConsent? consent,
    bool clearPhoto = false,
    bool clearConsent = false,
  }) {
    return FamilyMember(
      id: id,
      patientId: patientId,
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      photoAssetPath: clearPhoto ? null : (photoAssetPath ?? this.photoAssetPath),
      photoStoragePath: clearPhoto
          ? null
          : (photoStoragePath ?? this.photoStoragePath),
      isActive: isActive ?? this.isActive,
      consent: clearConsent ? null : (consent ?? this.consent),
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'patientId': patientId,
      'name': name,
      'relationship': relationship.id,
      'photoAssetPath': photoAssetPath,
      'photoStoragePath': photoStoragePath,
      'isActive': isActive,
      'consent': consent?.toJson(),
    };
  }

  factory FamilyMember.fromJson(Map<String, Object?> json) {
    final Object? consentJson = json['consent'];
    return FamilyMember(
      id: json['id']! as String,
      patientId: json['patientId']! as String,
      name: json['name']! as String,
      relationship: Relationship.fromId(json['relationship']! as String),
      photoAssetPath: json['photoAssetPath'] as String?,
      photoStoragePath: json['photoStoragePath'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      consent: consentJson is Map<String, Object?>
          ? PhotoConsent.fromJson(consentJson)
          : null,
    );
  }
}
