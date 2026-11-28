import 'package:dementia_care/data/models/alert_record.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/object_category.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';

/// The one place where domain IDs become localized display text.
String gameTitle(AppLocalizations l10n, GameType gameType) {
  return switch (gameType) {
    GameType.memoryRecall => l10n.gameMemoryRecallTitle,
    GameType.whoIsThis => l10n.gameWhoIsThisTitle,
    GameType.whatsMissing => l10n.gameWhatsMissingTitle,
    GameType.whereDoesItBelong => l10n.gameWhereDoesItBelongTitle,
    GameType.oddOneOut => l10n.gameOddOneOutTitle,
  };
}

String gameShortTitle(AppLocalizations l10n, GameType gameType) {
  return switch (gameType) {
    GameType.memoryRecall => l10n.gameMemoryRecallShort,
    GameType.whoIsThis => l10n.gameWhoIsThisShort,
    GameType.whatsMissing => l10n.gameWhatsMissingShort,
    GameType.whereDoesItBelong => l10n.gameWhereDoesItBelongShort,
    GameType.oddOneOut => l10n.gameOddOneOutShort,
  };
}

String gameDescription(AppLocalizations l10n, GameType gameType) {
  return switch (gameType) {
    GameType.memoryRecall => l10n.gameMemoryRecallDescription,
    GameType.whoIsThis => l10n.gameWhoIsThisDescription,
    GameType.whatsMissing => l10n.gameWhatsMissingDescription,
    GameType.whereDoesItBelong => l10n.gameWhereDoesItBelongDescription,
    GameType.oddOneOut => l10n.gameOddOneOutDescription,
  };
}

String difficultyName(AppLocalizations l10n, Difficulty difficulty) {
  return switch (difficulty) {
    Difficulty.easy => l10n.difficultyEasy,
    Difficulty.medium => l10n.difficultyMedium,
    Difficulty.advanced => l10n.difficultyAdvanced,
  };
}

String relationshipName(AppLocalizations l10n, Relationship relationship) {
  return switch (relationship) {
    Relationship.mother => l10n.relationshipMother,
    Relationship.father => l10n.relationshipFather,
    Relationship.son => l10n.relationshipSon,
    Relationship.daughter => l10n.relationshipDaughter,
    Relationship.spouse => l10n.relationshipSpouse,
    Relationship.wife => l10n.relationshipWife,
    Relationship.husband => l10n.relationshipHusband,
    Relationship.brother => l10n.relationshipBrother,
    Relationship.sister => l10n.relationshipSister,
    Relationship.sibling => l10n.relationshipSibling,
    Relationship.grandchild => l10n.relationshipGrandchild,
    Relationship.friend => l10n.relationshipFriend,
    Relationship.other => l10n.relationshipOther,
  };
}

String objectCategoryName(AppLocalizations l10n, ObjectCategory category) {
  return switch (category) {
    ObjectCategory.kitchen => l10n.categoryKitchen,
    ObjectCategory.bathroom => l10n.categoryBathroom,
    ObjectCategory.bedroom => l10n.categoryBedroom,
    ObjectCategory.livingRoom => l10n.categoryLivingRoom,
    ObjectCategory.clothing => l10n.categoryClothing,
    ObjectCategory.fruit => l10n.categoryFruit,
    ObjectCategory.vegetable => l10n.categoryVegetable,
    ObjectCategory.animal => l10n.categoryAnimal,
    ObjectCategory.garden => l10n.categoryGarden,
  };
}

String completionStatusName(
  AppLocalizations l10n,
  CompletionStatus status,
) {
  return switch (status) {
    CompletionStatus.completed => l10n.completionCompleted,
    CompletionStatus.exitedEarly => l10n.completionExitedEarly,
    CompletionStatus.abandoned => l10n.completionAbandoned,
  };
}

String alertTypeName(AppLocalizations l10n, AlertType type) {
  return switch (type) {
    AlertType.noActivity => l10n.alertNoActivityTitle,
    AlertType.reducedActivity => l10n.alertReducedActivityTitle,
    AlertType.increasedAssistance => l10n.alertIncreasedAssistanceTitle,
  };
}

String alertStateName(AppLocalizations l10n, AlertState state) {
  return switch (state) {
    AlertState.newAlert => l10n.alertStateNew,
    AlertState.acknowledged => l10n.alertStateAcknowledged,
    AlertState.reviewed => l10n.alertStateReviewed,
  };
}

String userRoleName(AppLocalizations l10n, UserRole role) {
  return switch (role) {
    UserRole.caregiver => l10n.roleCaregiver,
    UserRole.doctor => l10n.roleDoctor,
  };
}
