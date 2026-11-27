import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/sync_status.dart';
import 'package:uuid/uuid.dart';

/// Accumulates the fixed metric counters for one session and builds the record
/// saved locally. It never decides that a session "failed".
class SessionRecorder {
  SessionRecorder({
    required this.patientId,
    required this.gameType,
    required this.difficulty,
    DateTime? startedAt,
    String? sessionId,
    Uuid? uuid,
  }) : startedAt = startedAt ?? DateTime.now(),
       sessionId = sessionId ?? (uuid ?? const Uuid()).v4();

  final String patientId;
  final GameType gameType;
  final Difficulty difficulty;
  final DateTime startedAt;
  final String sessionId;

  int totalQuestions = 0;
  int firstAttemptCorrect = 0;
  int incorrectAttempts = 0;
  int hintsUsed = 0;

  void recordQuestion({
    required int wrongAttempts,
    required bool assistanceGiven,
  }) {
    totalQuestions += 1;
    if (wrongAttempts == 0 && !assistanceGiven) {
      firstAttemptCorrect += 1;
    }
    incorrectAttempts += wrongAttempts;
    if (assistanceGiven) {
      hintsUsed += 1;
    }
  }

  GameSession build({
    required CompletionStatus completionStatus,
    DateTime? endedAt,
    SyncStatus syncStatus = SyncStatus.pending,
  }) {
    final DateTime finished = endedAt ?? DateTime.now();
    final int duration = finished.difference(startedAt).inSeconds;
    return GameSession(
      sessionId: sessionId,
      patientId: patientId,
      gameType: gameType,
      startTime: startedAt,
      endTime: finished,
      durationSeconds: duration < 0 ? 0 : duration,
      difficulty: difficulty,
      totalQuestions: totalQuestions,
      firstAttemptCorrect: firstAttemptCorrect,
      incorrectAttempts: incorrectAttempts,
      hintsUsed: hintsUsed,
      completionStatus: completionStatus,
      syncStatus: syncStatus,
    );
  }
}
