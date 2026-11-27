import 'package:dementia_care/data/models/family_display_mode.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';

/// Per-game caregiver settings.
class GameSettings {
  const GameSettings({
    required this.gameType,
    required this.difficulty,
    this.questionsPerSession = 5,
  });

  final GameType gameType;
  final Difficulty difficulty;

  /// Questions for games 1–3; objects for Where Does It Belong?.
  final int questionsPerSession;

  GameSettings copyWith({
    Difficulty? difficulty,
    int? questionsPerSession,
  }) {
    return GameSettings(
      gameType: gameType,
      difficulty: difficulty ?? this.difficulty,
      questionsPerSession: questionsPerSession ?? this.questionsPerSession,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'gameType': gameType.id,
      'difficulty': difficulty.id,
      'questionsPerSession': questionsPerSession,
    };
  }

  factory GameSettings.fromJson(Map<String, Object?> json) {
    return GameSettings(
      gameType: GameType.fromId(json['gameType']! as String),
      difficulty: Difficulty.fromId(json['difficulty']! as String),
      questionsPerSession:
          (json['questionsPerSession'] as num?)?.toInt() ?? 5,
    );
  }
}

/// Caregiver-configurable alert thresholds. Defaults match the brief.
class AlertThresholds {
  const AlertThresholds({
    this.noActivityDays = 3,
    this.reducedActivityRatio = 0.5,
    this.increasedAssistanceMultiplier = 1.5,
    this.increasedAssistanceFloor = 0.3,
    this.minimumHistoryDays = 14,
  });

  final int noActivityDays;
  final double reducedActivityRatio;
  final double increasedAssistanceMultiplier;
  final double increasedAssistanceFloor;
  final int minimumHistoryDays;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'noActivityDays': noActivityDays,
      'reducedActivityRatio': reducedActivityRatio,
      'increasedAssistanceMultiplier': increasedAssistanceMultiplier,
      'increasedAssistanceFloor': increasedAssistanceFloor,
      'minimumHistoryDays': minimumHistoryDays,
    };
  }

  factory AlertThresholds.fromJson(Map<String, Object?> json) {
    return AlertThresholds(
      noActivityDays: (json['noActivityDays'] as num?)?.toInt() ?? 3,
      reducedActivityRatio:
          (json['reducedActivityRatio'] as num?)?.toDouble() ?? 0.5,
      increasedAssistanceMultiplier:
          (json['increasedAssistanceMultiplier'] as num?)?.toDouble() ?? 1.5,
      increasedAssistanceFloor:
          (json['increasedAssistanceFloor'] as num?)?.toDouble() ?? 0.3,
      minimumHistoryDays:
          (json['minimumHistoryDays'] as num?)?.toInt() ?? 14,
    );
  }
}

/// All caregiver-controlled settings for one patient.
class CareSettings {
  factory CareSettings.defaults(String patientId) {
    return CareSettings(
      patientId: patientId,
      games: <GameType, GameSettings>{
        for (final GameType gameType in GameType.values)
          gameType: GameSettings(
            gameType: gameType,
            difficulty: Difficulty.easy,
            questionsPerSession:
                gameType == GameType.whereDoesItBelong ? 8 : 5,
          ),
      },
    );
  }

  const CareSettings({
    required this.patientId,
    required this.games,
    this.observationSeconds = 8,
    this.stillMode = false,
    this.musicEnabled = true,
    this.musicVolume = 0.4,
    this.targetSessionsPerWeek = 5,
    this.familyDisplayMode = FamilyDisplayMode.relationship,
    this.alertThresholds = const AlertThresholds(),
  });

  final String patientId;
  final Map<GameType, GameSettings> games;
  final int observationSeconds;
  final bool stillMode;
  final bool musicEnabled;
  final double musicVolume;
  final int targetSessionsPerWeek;
  final FamilyDisplayMode familyDisplayMode;
  final AlertThresholds alertThresholds;

  GameSettings settingsFor(GameType gameType) {
    return games[gameType] ??
        GameSettings(gameType: gameType, difficulty: Difficulty.easy);
  }

  CareSettings copyWith({
    Map<GameType, GameSettings>? games,
    int? observationSeconds,
    bool? stillMode,
    bool? musicEnabled,
    double? musicVolume,
    int? targetSessionsPerWeek,
    FamilyDisplayMode? familyDisplayMode,
    AlertThresholds? alertThresholds,
  }) {
    return CareSettings(
      patientId: patientId,
      games: games ?? this.games,
      observationSeconds: observationSeconds ?? this.observationSeconds,
      stillMode: stillMode ?? this.stillMode,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      musicVolume: musicVolume ?? this.musicVolume,
      targetSessionsPerWeek:
          targetSessionsPerWeek ?? this.targetSessionsPerWeek,
      familyDisplayMode: familyDisplayMode ?? this.familyDisplayMode,
      alertThresholds: alertThresholds ?? this.alertThresholds,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'patientId': patientId,
      'games': <String, Object?>{
        for (final MapEntry<GameType, GameSettings> entry in games.entries)
          entry.key.id: entry.value.toJson(),
      },
      'observationSeconds': observationSeconds,
      'stillMode': stillMode,
      'musicEnabled': musicEnabled,
      'musicVolume': musicVolume,
      'targetSessionsPerWeek': targetSessionsPerWeek,
      'familyDisplayMode': familyDisplayMode.id,
      'alertThresholds': alertThresholds.toJson(),
    };
  }

  factory CareSettings.fromJson(Map<String, Object?> json) {
    final Object? gamesJson = json['games'];
    final Map<GameType, GameSettings> games = <GameType, GameSettings>{};
    if (gamesJson is Map<String, Object?>) {
      for (final MapEntry<String, Object?> entry in gamesJson.entries) {
        final Object? value = entry.value;
        if (value is Map<String, Object?>) {
          final GameSettings settings = GameSettings.fromJson(value);
          games[settings.gameType] = settings;
        }
      }
    }
    final Object? thresholdsJson = json['alertThresholds'];
    return CareSettings(
      patientId: json['patientId']! as String,
      games: games,
      observationSeconds:
          (json['observationSeconds'] as num?)?.toInt() ?? 8,
      stillMode: json['stillMode'] as bool? ?? false,
      musicEnabled: json['musicEnabled'] as bool? ?? true,
      musicVolume: (json['musicVolume'] as num?)?.toDouble() ?? 0.4,
      targetSessionsPerWeek:
          (json['targetSessionsPerWeek'] as num?)?.toInt() ?? 5,
      familyDisplayMode: FamilyDisplayMode.fromId(
        (json['familyDisplayMode'] as String?) ??
            FamilyDisplayMode.relationship.id,
      ),
      alertThresholds: thresholdsJson is Map<String, Object?>
          ? AlertThresholds.fromJson(thresholdsJson)
          : const AlertThresholds(),
    );
  }
}
