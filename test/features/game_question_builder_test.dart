import 'dart:math';

import 'package:dementia_care/data/models/family_display_mode.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/data/models/photo_consent.dart';
import 'package:dementia_care/features/games/application/game_question_builder.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_object.dart';
import 'package:dementia_care/features/games/domain/game_rounds.dart';
import 'package:dementia_care/features/games/domain/object_catalog.dart';
import 'package:dementia_care/features/games/domain/object_category.dart';
import 'package:flutter_test/flutter_test.dart';

FamilyMember member({
  required String id,
  required String name,
  required Relationship relationship,
}) {
  return FamilyMember(
    id: id,
    patientId: 'p1',
    name: name,
    relationship: relationship,
    photoAssetPath: 'assets/images/family/portrait_daughter.png',
    consent: PhotoConsent(
      recordedAt: DateTime(2026, 1, 1),
      recordedByName: 'Caregiver',
      patientOrGuardianConfirmed: true,
      personPicturedConfirmed: true,
    ),
  );
}

void main() {
  group('memory recall questions', () {
    test('builds the requested number of valid rounds', () {
      final List<MemoryRound> rounds = GameQuestionBuilder.memoryRecall(
        pool: objectCatalog,
        difficulty: Difficulty.easy,
        questionCount: 5,
        random: Random(1),
      );
      expect(rounds, hasLength(5));
      for (final MemoryRound round in rounds) {
        expect(round.shownObjects.length, inInclusiveRange(2, 3));
        expect(round.shownObjects, contains(round.target));
        expect(round.choices, hasLength(2));
        expect(round.choices, contains(round.target));
        expect(round.shownObjects, isNot(round.choices));
      }
    });

    test('difficulty increases the number of objects to remember', () {
      final List<MemoryRound> easy = GameQuestionBuilder.memoryRecall(
        pool: objectCatalog,
        difficulty: Difficulty.easy,
        questionCount: 8,
        random: Random(3),
      );
      final List<MemoryRound> advanced = GameQuestionBuilder.memoryRecall(
        pool: objectCatalog,
        difficulty: Difficulty.advanced,
        questionCount: 8,
        random: Random(3),
      );
      final int easyTotal = easy.fold(
        0,
        (int sum, MemoryRound round) => sum + round.shownObjects.length,
      );
      final int advancedTotal = advanced.fold(
        0,
        (int sum, MemoryRound round) => sum + round.shownObjects.length,
      );
      expect(advancedTotal, greaterThan(easyTotal));
    });
  });

  group('what is missing questions', () {
    test('the missing object is always one of the shown objects', () {
      final List<MissingRound> rounds = GameQuestionBuilder.whatsMissing(
        pool: objectCatalog,
        difficulty: Difficulty.advanced,
        questionCount: 6,
        random: Random(7),
      );
      expect(rounds, hasLength(6));
      for (final MissingRound round in rounds) {
        expect(round.shownObjects, contains(round.missing));
        expect(round.choices, contains(round.missing));
        expect(round.choices.length, inInclusiveRange(2, 3));
        expect(
          round.shownObjects.map((GameObject object) => object.id).toSet(),
          hasLength(round.shownObjects.length),
        );
        expect(
          round.choices.map((GameObject object) => object.id).toSet(),
          hasLength(round.choices.length),
        );
      }
    });
  });

  group('who is this questions', () {
    test('uses available photos when fewer than four are valid', () {
      final List<FamilyRound> rounds = GameQuestionBuilder.whoIsThis(
        members: <FamilyMember>[
          member(
            id: 'a',
            name: 'Asha',
            relationship: Relationship.daughter,
          ),
          member(
            id: 'b',
            name: 'Bela',
            relationship: Relationship.son,
          ),
        ],
        requestedMode: FamilyDisplayMode.relationship,
        difficulty: Difficulty.easy,
        questionCount: 4,
        random: Random(1),
      );
      expect(rounds, hasLength(4));
      for (final FamilyRound round in rounds) {
        expect(round.choices, hasLength(2));
      }
    });

    test('offers three options when three photos are valid', () {
      final List<FamilyRound> rounds = GameQuestionBuilder.whoIsThis(
        members: <FamilyMember>[
          member(
            id: 'a',
            name: 'Asha',
            relationship: Relationship.daughter,
          ),
          member(
            id: 'b',
            name: 'Bela',
            relationship: Relationship.son,
          ),
          member(
            id: 'c',
            name: 'Chirag',
            relationship: Relationship.friend,
          ),
        ],
        requestedMode: FamilyDisplayMode.relationship,
        difficulty: Difficulty.easy,
        questionCount: 3,
        random: Random(3),
      );
      expect(rounds, hasLength(3));
      for (final FamilyRound round in rounds) {
        expect(round.choices, hasLength(3));
      }
    });

    test('falls back to names when two people share a relationship', () {
      final List<FamilyRound> rounds = GameQuestionBuilder.whoIsThis(
        members: <FamilyMember>[
          member(
            id: 'a',
            name: 'Asha',
            relationship: Relationship.daughter,
          ),
          member(
            id: 'b',
            name: 'Bela',
            relationship: Relationship.daughter,
          ),
          member(
            id: 'c',
            name: 'Chirag',
            relationship: Relationship.son,
          ),
          member(
            id: 'd',
            name: 'Deepa',
            relationship: Relationship.friend,
          ),
        ],
        requestedMode: FamilyDisplayMode.relationship,
        difficulty: Difficulty.easy,
        questionCount: 4,
        random: Random(2),
      );
      expect(rounds, hasLength(4));
      for (final FamilyRound round in rounds) {
        expect(round.mode, FamilyDisplayMode.name);
        expect(round.choices, hasLength(4));
        expect(
          round.choices.map((FamilyOption option) => option.id).toSet(),
          hasLength(4),
        );
      }
    });

    test('skips members without a valid photo or consent', () {
      final FamilyMember hidden = FamilyMember(
        id: 'hidden',
        patientId: 'p1',
        name: 'No photo',
        relationship: Relationship.friend,
        consent: null,
      );
      final List<FamilyRound> rounds = GameQuestionBuilder.whoIsThis(
        members: <FamilyMember>[
          member(
            id: 'a',
            name: 'Asha',
            relationship: Relationship.daughter,
          ),
          member(
            id: 'b',
            name: 'Bela',
            relationship: Relationship.son,
          ),
          member(
            id: 'c',
            name: 'Chirag',
            relationship: Relationship.grandchild,
          ),
          member(
            id: 'd',
            name: 'Deepa',
            relationship: Relationship.wife,
          ),
          hidden,
        ],
        requestedMode: FamilyDisplayMode.relationship,
        difficulty: Difficulty.easy,
        questionCount: 4,
        random: Random(4),
      );
      expect(rounds, hasLength(4));
      for (final FamilyRound round in rounds) {
        expect(round.target.id, isNot('hidden'));
        expect(round.choices, hasLength(4));
      }
    });

    test('every difficulty offers exactly four options', () {
      for (final Difficulty difficulty in Difficulty.values) {
        final List<FamilyRound> rounds = GameQuestionBuilder.whoIsThis(
          members: <FamilyMember>[
            member(
              id: 'a',
              name: 'Asha',
              relationship: Relationship.daughter,
            ),
            member(
              id: 'b',
              name: 'Bela',
              relationship: Relationship.son,
            ),
            member(
              id: 'c',
              name: 'Chirag',
              relationship: Relationship.grandchild,
            ),
            member(
              id: 'd',
              name: 'Deepa',
              relationship: Relationship.wife,
            ),
          ],
          requestedMode: FamilyDisplayMode.relationship,
          difficulty: difficulty,
          questionCount: 4,
          random: Random(9),
        );
        expect(rounds, hasLength(4));
        for (final FamilyRound round in rounds) {
          expect(round.choices, hasLength(4));
        }
      }
    });
  });

  group('where does it belong questions', () {
    test('every object belongs to one of the offered baskets', () {
      for (final Difficulty difficulty in Difficulty.values) {
        final List<SortingRound> rounds =
            GameQuestionBuilder.whereDoesItBelong(
              pool: objectCatalog,
              difficulty: difficulty,
              questionCount: 8,
              random: Random(8),
            );
        expect(rounds, hasLength(8));
        for (final SortingRound round in rounds) {
          expect(
            round.baskets,
            contains(round.object.categoryId),
          );
          expect(round.baskets.length, difficulty.sortingBasketCount);
          expect(
            round.baskets.map((ObjectCategory c) => c.id).toSet().length,
            round.baskets.length,
          );
        }
      }
    });

    test('fall-duration floors match the brief', () {
      expect(
        Difficulty.easy.sortingFallDuration,
        greaterThanOrEqualTo(const Duration(seconds: 15)),
      );
      expect(
        Difficulty.medium.sortingFallDuration,
        greaterThanOrEqualTo(const Duration(seconds: 12)),
      );
      expect(
        Difficulty.advanced.sortingFallDuration,
        greaterThanOrEqualTo(const Duration(seconds: 10)),
      );
    });
  });
}
