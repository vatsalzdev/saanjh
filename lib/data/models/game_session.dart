import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/sync_status.dart';

/// One played session.
///
/// [sessionId] is a UUID v4 generated on the device. The same value is used as
/// the remote document ID, so repeated syncs update rather than duplicate.
class GameSession {
  const GameSession({
    required this.sessionId,
    required this.patientId,
    required this.gameType,
    required this.startTime,
    this.endTime,
    required this.durationSeconds,
    required this.difficulty,
    required this.totalQuestions,
    required this.firstAttemptCorrect,
    required this.incorrectAttempts,
    required this.hintsUsed,
    required this.completionStatus,
    this.syncStatus = SyncStatus.pending,
    this.schemaVersion = 1,
  });

  final String sessionId;
  final String patientId;
  final GameType gameType;
  final DateTime startTime;
  final DateTime? endTime;
  final int durationSeconds;
  final Difficulty difficulty;
  final int totalQuestions;
  final int firstAttemptCorrect;
  final int incorrectAttempts;
  final int hintsUsed;
  final CompletionStatus completionStatus;
  final SyncStatus syncStatus;
  final int schemaVersion;

  /// Correct on the first selection, with no hint, divided by questions asked.
  double get responseAccuracy {
    if (totalQuestions <= 0) {
      return 0;
    }
    return (firstAttemptCorrect / totalQuestions).clamp(0.0, 1.0);
  }

  /// Hints used divided by questions asked. Instruction replays do not count.
  double get assistanceRate {
    if (totalQuestions <= 0) {
      return 0;
    }
    return (hintsUsed / totalQuestions).clamp(0.0, 1.0);
  }

  bool get isCompleted => completionStatus == CompletionStatus.completed;

  GameSession copyWith({
    DateTime? endTime,
    int? durationSeconds,
    int? totalQuestions,
    int? firstAttemptCorrect,
    int? incorrectAttempts,
    int? hintsUsed,
    CompletionStatus? completionStatus,
    SyncStatus? syncStatus,
    int? schemaVersion,
  }) {
    return GameSession(
      sessionId: sessionId,
      patientId: patientId,
      gameType: gameType,
      startTime: startTime,
      endTime: endTime ?? this.endTime,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      difficulty: difficulty,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      firstAttemptCorrect: firstAttemptCorrect ?? this.firstAttemptCorrect,
      incorrectAttempts: incorrectAttempts ?? this.incorrectAttempts,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      completionStatus: completionStatus ?? this.completionStatus,
      syncStatus: syncStatus ?? this.syncStatus,
      schemaVersion: schemaVersion ?? this.schemaVersion,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'sessionId': sessionId,
      'patientId': patientId,
      'gameType': gameType.id,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'durationSeconds': durationSeconds,
      'difficulty': difficulty.id,
      'totalQuestions': totalQuestions,
      'firstAttemptCorrect': firstAttemptCorrect,
      'incorrectAttempts': incorrectAttempts,
      'hintsUsed': hintsUsed,
      'completionStatus': completionStatus.id,
      'syncStatus': syncStatus.id,
      'schemaVersion': schemaVersion,
    };
  }

  factory GameSession.fromJson(Map<String, Object?> json) {
    final Object? end = json['endTime'];
    return GameSession(
      sessionId: json['sessionId']! as String,
      patientId: json['patientId']! as String,
      gameType: GameType.fromId(json['gameType']! as String),
      startTime: DateTime.parse(json['startTime']! as String),
      endTime: end is String ? DateTime.parse(end) : null,
      durationSeconds: (json['durationSeconds']! as num).toInt(),
      difficulty: Difficulty.fromId(json['difficulty']! as String),
      totalQuestions: (json['totalQuestions']! as num).toInt(),
      firstAttemptCorrect: (json['firstAttemptCorrect']! as num).toInt(),
      incorrectAttempts: (json['incorrectAttempts']! as num).toInt(),
      hintsUsed: (json['hintsUsed']! as num).toInt(),
      completionStatus: CompletionStatus.fromId(
        json['completionStatus']! as String,
      ),
      syncStatus: SyncStatus.fromId(
        (json['syncStatus'] as String?) ?? SyncStatus.pending.id,
      ),
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
    );
  }
}
