import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/photo_consent.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/data/models/user_gender.dart';
import 'package:dementia_care/data/models/user_profile.dart';

const String portraitSon = 'assets/images/family/portrait_son.png';
const String portraitDaughter = 'assets/images/family/portrait_daughter.png';
const String portraitGrandson = 'assets/images/family/portrait_grandson.png';
const String portraitWife = 'assets/images/family/portrait_wife.png';
const String portraitHusband = 'assets/images/family/portrait_husband.png';

/// Builds a small, familiar family from the profile's age and gender.
///
/// The app never asks for real relatives. Every generated member uses a bundled
/// portrait and a complete consent record so Who Is This? can always start.
abstract final class FamilyGenerator {
  static const int minimumMembers = 4;

  static List<FamilyMember> generate(UserProfile profile, {DateTime? now}) {
    final DateTime createdAt = now ?? DateTime.now();
    final List<_FamilySpec> specs = _specsFor(profile);
    return <FamilyMember>[
      for (final _FamilySpec spec in specs)
        _member(
          patientId: profile.id,
          spec: spec,
          createdAt: createdAt,
        ),
    ];
  }

  /// Pads a short family list with generic friends so the game stays playable.
  static List<FamilyMember> padWithFriends({
    required String patientId,
    required List<FamilyMember> members,
    DateTime? now,
  }) {
    final List<FamilyMember> result = List<FamilyMember>.of(members);
    final Set<String> ids = <String>{
      for (final FamilyMember member in result) member.id,
    };
    final DateTime createdAt = now ?? DateTime.now();
    const List<_FamilySpec> friends = <_FamilySpec>[
      _FamilySpec(Relationship.friend, 'Neha', portraitDaughter),
      _FamilySpec(Relationship.friend, 'Vikram', portraitSon),
      _FamilySpec(Relationship.friend, 'Isha', portraitGrandson),
      _FamilySpec(Relationship.friend, 'Anil', portraitHusband),
    ];
    for (int i = 0; result.length < minimumMembers && i < friends.length; i += 1) {
      final _FamilySpec spec = friends[i];
      final String id = 'generated_${patientId}_friend_$i';
      if (ids.contains(id)) {
        continue;
      }
      result.add(_member(patientId: patientId, spec: spec, createdAt: createdAt, id: id));
      ids.add(id);
    }
    return result;
  }

  static List<_FamilySpec> _specsFor(UserProfile profile) {
    final bool female = profile.gender == UserGender.female;
    final _FamilySpec spouse = female
        ? const _FamilySpec(Relationship.husband, 'Ramesh', portraitHusband)
        : const _FamilySpec(Relationship.wife, 'Sunita', portraitWife);

    if (profile.age < 18) {
      return const <_FamilySpec>[
        _FamilySpec(Relationship.mother, 'Maa', portraitWife),
        _FamilySpec(Relationship.father, 'Papa', portraitHusband),
        _FamilySpec(Relationship.brother, 'Rohan', portraitSon),
        _FamilySpec(Relationship.sister, 'Priya', portraitDaughter),
      ];
    }
    if (profile.age < 30) {
      return <_FamilySpec>[
        spouse,
        if (profile.gender == UserGender.female) ...<_FamilySpec>[
          const _FamilySpec(Relationship.mother, 'Maa', portraitWife),
          const _FamilySpec(Relationship.father, 'Papa', portraitSon),
          const _FamilySpec(Relationship.daughter, 'Ananya', portraitDaughter),
        ] else ...<_FamilySpec>[
          const _FamilySpec(Relationship.mother, 'Maa', portraitDaughter),
          const _FamilySpec(Relationship.father, 'Papa', portraitHusband),
          const _FamilySpec(Relationship.son, 'Aarav', portraitSon),
        ],
      ];
    }
    if (profile.age < 60) {
      return <_FamilySpec>[
        spouse,
        const _FamilySpec(Relationship.son, 'Arjun', portraitSon),
        const _FamilySpec(Relationship.daughter, 'Ananya', portraitDaughter),
        if (profile.gender == UserGender.female)
          const _FamilySpec(Relationship.sister, 'Priya', portraitWife)
        else
          const _FamilySpec(Relationship.brother, 'Rohan', portraitHusband),
      ];
    }
    return <_FamilySpec>[
      if (profile.gender == UserGender.other)
        const _FamilySpec(Relationship.spouse, 'Partner', portraitWife)
      else
        spouse,
      const _FamilySpec(Relationship.son, 'Arjun', portraitSon),
      const _FamilySpec(Relationship.daughter, 'Ananya', portraitDaughter),
      const _FamilySpec(Relationship.grandchild, 'Aarav', portraitGrandson),
    ];
  }

  static FamilyMember _member({
    required String patientId,
    required _FamilySpec spec,
    required DateTime createdAt,
    String? id,
  }) {
    return FamilyMember(
      id: id ?? 'generated_${patientId}_${spec.relationship.id}',
      patientId: patientId,
      name: spec.name,
      relationship: spec.relationship,
      photoAssetPath: spec.assetPath,
      consent: PhotoConsent(
        recordedAt: createdAt,
        recordedByName: 'Saanjh',
        patientOrGuardianConfirmed: true,
        personPicturedConfirmed: true,
      ),
    );
  }
}

class _FamilySpec {
  const _FamilySpec(this.relationship, this.name, this.assetPath);

  final Relationship relationship;
  final String name;
  final String assetPath;
}
