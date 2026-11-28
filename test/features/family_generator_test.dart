import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/data/models/user_gender.dart';
import 'package:dementia_care/data/models/user_profile.dart';
import 'package:dementia_care/features/profile/application/family_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  UserProfile profile({
    required int age,
    UserGender gender = UserGender.female,
    String id = 'patient_test',
  }) {
    return UserProfile(
      id: id,
      name: 'Test',
      age: age,
      gender: gender,
      createdAt: DateTime(2026, 6, 15),
    );
  }

  final List<String> assets = FamilyGenerator.generate(
    profile(age: 40),
  ).map((FamilyMember member) => member.photoAssetPath ?? '').toList();

  test('every generated portrait is a bundled family photo', () {
    expect(assets, isNotEmpty);
    for (final String asset in assets) {
      expect(asset, startsWith('assets/images/family/portrait_'));
      expect(asset, endsWith('.png'));
    }
  });

  test('every age band generates at least four game-ready members', () {
    for (final int age in <int>[5, 17, 18, 29, 30, 59, 60, 110]) {
      for (final UserGender gender in UserGender.values) {
        final List<FamilyMember> members = FamilyGenerator.generate(
          profile(age: age, gender: gender),
        );
        expect(members.length, greaterThanOrEqualTo(4), reason: '$age $gender');
        expect(
          members.every((FamilyMember member) => member.canShowPhoto),
          isTrue,
          reason: '$age $gender',
        );
        expect(
          members.map((FamilyMember member) => member.id).toSet(),
          hasLength(members.length),
          reason: '$age $gender',
        );
      }
    }
  });

  test('under 18 has no spouse or children', () {
    final List<Relationship> relationships = FamilyGenerator.generate(
      profile(age: 12),
    ).map((FamilyMember member) => member.relationship).toList();
    expect(
      relationships,
      containsAll(<Relationship>[
        Relationship.mother,
        Relationship.father,
        Relationship.brother,
        Relationship.sister,
      ]),
    );
    expect(relationships, isNot(contains(Relationship.wife)));
    expect(relationships, isNot(contains(Relationship.husband)));
    expect(relationships, isNot(contains(Relationship.son)));
    expect(relationships, isNot(contains(Relationship.daughter)));
  });

  test('18 to 29 adds the gender-matched spouse and one young child', () {
    final List<Relationship> female = FamilyGenerator.generate(
      profile(age: 25),
    ).map((FamilyMember member) => member.relationship).toList();
    expect(female, contains(Relationship.husband));
    expect(female, contains(Relationship.daughter));

    final List<Relationship> male = FamilyGenerator.generate(
      profile(age: 25, gender: UserGender.male),
    ).map((FamilyMember member) => member.relationship).toList();
    expect(male, contains(Relationship.wife));
    expect(male, contains(Relationship.son));
  });

  test('30 to 59 adds a son, daughter and sibling', () {
    final List<Relationship> relationships = FamilyGenerator.generate(
      profile(age: 45, gender: UserGender.male),
    ).map((FamilyMember member) => member.relationship).toList();
    expect(
      relationships,
      containsAll(<Relationship>[
        Relationship.wife,
        Relationship.son,
        Relationship.daughter,
        Relationship.brother,
      ]),
    );
  });

  test('60 and over adds a grandchild', () {
    final List<Relationship> relationships = FamilyGenerator.generate(
      profile(age: 75),
    ).map((FamilyMember member) => member.relationship).toList();
    expect(
      relationships,
      containsAll(<Relationship>[
        Relationship.husband,
        Relationship.son,
        Relationship.daughter,
        Relationship.grandchild,
      ]),
    );
  });

  test('a short family is padded with consented generic friends', () {
    final List<FamilyMember> padded = FamilyGenerator.padWithFriends(
      patientId: 'patient_test',
      members: <FamilyMember>[
        FamilyGenerator.generate(profile(age: 40)).first,
      ],
    );
    expect(padded.length, 4);
    expect(padded.every((FamilyMember member) => member.canShowPhoto), isTrue);
    expect(
      padded.map((FamilyMember member) => member.id).toSet(),
      hasLength(4),
    );
    expect(
      padded.every((FamilyMember member) => member.patientId == 'patient_test'),
      isTrue,
    );
  });

  test('padding leaves an already full family alone', () {
    final List<FamilyMember> members = FamilyGenerator.generate(
      profile(age: 40),
    );
    expect(FamilyGenerator.padWithFriends(
      patientId: 'patient_test',
      members: members,
    ), hasLength(members.length));
  });
}
