import 'package:dementia_care/data/models/family_display_mode.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/features/games/domain/game_object.dart';
import 'package:dementia_care/features/games/domain/object_category.dart';

/// One Memory Recall question: a small set is shown, then one target is asked
/// about among unseen distractors.
class MemoryRound {
  const MemoryRound({
    required this.shownObjects,
    required this.target,
    required this.choices,
  });

  final List<GameObject> shownObjects;
  final GameObject target;
  final List<GameObject> choices;
}

/// One What's Missing? question.
class MissingRound {
  const MissingRound({
    required this.shownObjects,
    required this.missing,
    required this.choices,
  });

  final List<GameObject> shownObjects;
  final GameObject missing;
  final List<GameObject> choices;
}

/// A Who Is This? option. Display text is resolved by the UI from either the
/// relationship ID or the person's own name; neither is stored as English text.
class FamilyOption {
  const FamilyOption({
    required this.id,
    required this.memberId,
    required this.personName,
    required this.relationship,
  });

  final String id;
  final String memberId;
  final String personName;
  final Relationship relationship;
}

class FamilyRound {
  const FamilyRound({
    required this.target,
    required this.mode,
    required this.choices,
    required this.correctOptionId,
  });

  final FamilyMember target;
  final FamilyDisplayMode mode;
  final List<FamilyOption> choices;
  final String correctOptionId;
}

class SortingRound {
  const SortingRound({required this.object, required this.baskets});

  final GameObject object;
  final List<ObjectCategory> baskets;
}
