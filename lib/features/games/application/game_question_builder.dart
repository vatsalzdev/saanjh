import 'dart:math';

import 'package:dementia_care/data/models/family_display_mode.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_object.dart';
import 'package:dementia_care/features/games/domain/game_rounds.dart';
import 'package:dementia_care/features/games/domain/object_category.dart';

/// Pure, testable question builders. All randomness accepts a [Random] so tests
/// can run deterministically.
abstract final class GameQuestionBuilder {
  /// Custom photos win over bundled placeholders. A missing custom file is
  /// handled by the image widget's fallback, never by silently showing a
  /// placeholder for a different person.
  static String? familyPhotoPath(FamilyMember member) =>
      member.photoStoragePath ?? member.photoAssetPath;

  static List<T> _sample<T>(List<T> items, int count, Random random) {
    final List<T> copy = List<T>.of(items)..shuffle(random);
    return copy.take(count).toList(growable: false);
  }

  static List<MemoryRound> memoryRecall({
    required List<GameObject> pool,
    required Difficulty difficulty,
    required int questionCount,
    Random? random,
  }) {
    final Random rng = random ?? Random();
    if (pool.length < 3) {
      return const <MemoryRound>[];
    }
    final List<MemoryRound> rounds = <MemoryRound>[];
    for (int i = 0; i < questionCount; i += 1) {
      final int spread =
          difficulty.memoryMaxObjects - difficulty.memoryMinObjects;
      final int shownCount =
          difficulty.memoryMinObjects + (spread > 0 ? rng.nextInt(spread + 1) : 0);
      final List<GameObject> shown = _sample(
        pool,
        min(shownCount, pool.length - 1),
        rng,
      );
      final GameObject target = shown[rng.nextInt(shown.length)];
      final List<GameObject> distractors = _sample(
        pool.where((GameObject object) => !shown.contains(object)).toList(),
        difficulty.memoryChoiceCount - 1,
        rng,
      );
      final List<GameObject> choices = <GameObject>[target, ...distractors]
        ..shuffle(rng);
      rounds.add(
        MemoryRound(shownObjects: shown, target: target, choices: choices),
      );
    }
    return rounds;
  }

  static List<MissingRound> whatsMissing({
    required List<GameObject> pool,
    required Difficulty difficulty,
    required int questionCount,
    Random? random,
  }) {
    final Random rng = random ?? Random();
    if (pool.length < 4) {
      return const <MissingRound>[];
    }
    final List<MissingRound> rounds = <MissingRound>[];
    for (int i = 0; i < questionCount; i += 1) {
      final int shownCount = min(
        difficulty.whatsMissingObjectCount,
        pool.length,
      );
      final List<GameObject> shown = _sample(pool, shownCount, rng);
      final GameObject missing = shown[rng.nextInt(shown.length)];
      final List<GameObject> others = shown
          .where((GameObject object) => object.id != missing.id)
          .toList();
      final List<GameObject> choices = <GameObject>[
        missing,
        ..._sample(others, min(2, others.length), rng),
      ]..shuffle(rng);
      rounds.add(
        MissingRound(shownObjects: shown, missing: missing, choices: choices),
      );
    }
    return rounds;
  }

  static List<FamilyRound> whoIsThis({
    required List<FamilyMember> members,
    required FamilyDisplayMode requestedMode,
    required Difficulty difficulty,
    required int questionCount,
    Random? random,
  }) {
    final Random rng = random ?? Random();
    const int maxOptionCount = 4;
    final List<FamilyMember> valid = members
        .where(
          (FamilyMember member) => member.isActive && member.canShowPhoto,
        )
        .toList(growable: false);
    if (valid.length < 2) {
      return const <FamilyRound>[];
    }
    final int optionCount = min(maxOptionCount, valid.length);

    final Map<Relationship, int> relationshipCounts =
        <Relationship, int>{};
    for (final FamilyMember member in valid) {
      relationshipCounts[member.relationship] =
          (relationshipCounts[member.relationship] ?? 0) + 1;
    }
    final bool anyDuplicateRelationship = relationshipCounts.values.any(
      (int count) => count > 1,
    );
    final FamilyDisplayMode mode =
        requestedMode == FamilyDisplayMode.name || anyDuplicateRelationship
        ? FamilyDisplayMode.name
        : FamilyDisplayMode.relationship;

    final List<FamilyRound> rounds = <FamilyRound>[];
    final List<FamilyMember> order = List<FamilyMember>.of(valid)..shuffle(rng);
    final int targetCount = min(questionCount, order.length * 2);
    for (int i = 0; i < targetCount; i += 1) {
      final FamilyMember target = order[i % order.length];
      final List<FamilyOption> options = _familyOptions(
        target: target,
        all: valid,
        mode: mode,
        optionCount: optionCount,
        random: rng,
      );
      if (options.length != optionCount) {
        continue;
      }
      final FamilyOption correct = options.firstWhere(
        (FamilyOption option) => option.memberId == target.id,
      );
      rounds.add(
        FamilyRound(
          target: target,
          mode: mode,
          choices: options,
          correctOptionId: correct.id,
        ),
      );
    }
    return rounds;
  }

  static List<FamilyOption> _familyOptions({
    required FamilyMember target,
    required List<FamilyMember> all,
    required FamilyDisplayMode mode,
    required int optionCount,
    required Random random,
  }) {
    if (mode == FamilyDisplayMode.relationship) {
      final List<FamilyOption> options = <FamilyOption>[
        FamilyOption(
          id: target.relationship.id,
          memberId: target.id,
          personName: target.name,
          relationship: target.relationship,
        ),
      ];
      final List<FamilyMember> others = all
          .where(
            (FamilyMember member) =>
                member.relationship != target.relationship,
          )
          .toList()
        ..shuffle(random);
      for (final FamilyMember member in others) {
        if (options.length >= optionCount) {
          break;
        }
        if (options.any(
          (FamilyOption option) => option.relationship == member.relationship,
        )) {
          continue;
        }
        options.add(
          FamilyOption(
            id: member.relationship.id,
            memberId: member.id,
            personName: member.name,
            relationship: member.relationship,
          ),
        );
      }
      return options..shuffle(random);
    }

    final List<FamilyMember> others = all
        .where((FamilyMember member) => member.id != target.id)
        .toList()
      ..shuffle(random);
    final List<FamilyOption> options = <FamilyOption>[
      FamilyOption(
        id: target.id,
        memberId: target.id,
        personName: target.name,
        relationship: target.relationship,
      ),
      for (final FamilyMember member in others.take(optionCount - 1))
        FamilyOption(
          id: member.id,
          memberId: member.id,
          personName: member.name,
          relationship: member.relationship,
        ),
    ];
    return options..shuffle(random);
  }

  static List<SortingRound> whereDoesItBelong({
    required List<GameObject> pool,
    required Difficulty difficulty,
    required int questionCount,
    Random? random,
  }) {
    final Random rng = random ?? Random();
    final Map<ObjectCategory, List<GameObject>> byCategory =
        <ObjectCategory, List<GameObject>>{};
    for (final GameObject object in pool) {
      byCategory.putIfAbsent(object.categoryId, () => <GameObject>[]).add(object);
    }
    final List<ObjectCategory> allCategories = byCategory.keys.toList()
      ..shuffle(rng);
    final List<ObjectCategory> baskets = allCategories
        .take(difficulty.sortingBasketCount)
        .toList(growable: false);
    if (baskets.length < 2) {
      return const <SortingRound>[];
    }
    final List<GameObject> candidates = pool
        .where((GameObject object) => baskets.contains(object.categoryId))
        .toList()
      ..shuffle(rng);
    if (candidates.isEmpty) {
      return const <SortingRound>[];
    }
    return <SortingRound>[
      for (int i = 0; i < questionCount; i += 1)
        SortingRound(
          object: candidates[i % candidates.length],
          baskets: baskets,
        ),
    ];
  }
}
