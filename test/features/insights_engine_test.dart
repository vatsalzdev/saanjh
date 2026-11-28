import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/sync_status.dart';
import 'package:dementia_care/features/patient/application/insights_engine.dart';
import 'package:flutter_test/flutter_test.dart';

GameSession _session({
  required String id,
  required DateTime start,
  required GameType game,
  required int correct,
}) {
  return GameSession(
    sessionId: id,
    patientId: 'patient-meera',
    gameType: game,
    startTime: start,
    endTime: start.add(const Duration(minutes: 5)),
    durationSeconds: 300,
    difficulty: Difficulty.easy,
    totalQuestions: 5,
    firstAttemptCorrect: correct,
    incorrectAttempts: 5 - correct,
    hintsUsed: 0,
    completionStatus: CompletionStatus.completed,
    syncStatus: SyncStatus.pending,
  );
}

void main() {
  final DateTime now = DateTime(2026, 11, 28, 10);
  final DateTime today = DateTime(2026, 11, 28, 9);

  test('a 20 point gain across two seven-day windows is reported clearly', () {
    final List<GameSession> sessions = <GameSession>[
      for (int day = 0; day < 3; day += 1)
        _session(
          id: 'recent-memory-$day',
          start: today.subtract(Duration(days: day)),
          game: GameType.memoryRecall,
          correct: 4,
        ),
      for (int day = 3; day < 5; day += 1)
        _session(
          id: 'recent-who-$day',
          start: today.subtract(Duration(days: day)),
          game: GameType.whoIsThis,
          correct: 4,
        ),
      for (int day = 7; day < 12; day += 1)
        _session(
          id: 'previous-memory-$day',
          start: today.subtract(Duration(days: day)),
          game: GameType.memoryRecall,
          correct: 3,
        ),
    ];

    final PatientInsights insights = InsightsEngine.analyze(
      sessions,
      now: now,
    );

    expect(insights.last7DaysSessions, 5);
    expect(insights.previous7DaysSessions, 5);
    expect(insights.last7DaysAccuracyPercent, closeTo(80, 0.001));
    expect(insights.previous7DaysAccuracyPercent, closeTo(60, 0.001));
    expect(insights.accuracyChangePercent, closeTo(20, 0.001));
    expect(
      insights.accuracyChangeLabel,
      '+20% improvement in average accuracy',
    );
    expect(insights.mostPlayedGame, GameType.memoryRecall);
    expect(insights.bestPerformingGame, GameType.whoIsThis);
    expect(insights.averageSessionMinutes, closeTo(5, 0.001));
    expect(insights.summary, contains('+20% improvement'));
    expect(insights.summary, contains('Most played: Memory Recall'));
    expect(
      insights.summary,
      contains('Highest average accuracy: Who Is This'),
    );
    expect(insights.summary, contains('not a clinical assessment'));
  });

  test('an empty report stays quiet and never divides by zero', () {
    final PatientInsights insights = InsightsEngine.analyze(
      const <GameSession>[],
      now: now,
    );

    expect(insights.last7DaysSessions, 0);
    expect(insights.previous7DaysSessions, 0);
    expect(insights.accuracyChangePercent, 0);
    expect(insights.mostPlayedGame, isNull);
    expect(insights.bestPerformingGame, isNull);
    expect(insights.averageSessionMinutes, 0);
    expect(insights.accuracyChangeLabel, 'No change in average accuracy');
  });
}
