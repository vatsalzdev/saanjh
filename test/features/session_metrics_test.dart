import 'package:dementia_care/features/dashboard/domain/activity_series.dart';
import 'package:dementia_care/features/games/application/session_recorder.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/session_metrics.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:flutter_test/flutter_test.dart';

GameSession session({
  required String id,
  required DateTime start,
  int correct = 3,
  int total = 5,
  int hints = 1,
  int incorrect = 1,
  CompletionStatus status = CompletionStatus.completed,
  GameType game = GameType.memoryRecall,
}) {
  return GameSession(
    sessionId: id,
    patientId: 'p1',
    gameType: game,
    startTime: start,
    endTime: start.add(const Duration(minutes: 3)),
    durationSeconds: 180,
    difficulty: Difficulty.easy,
    totalQuestions: total,
    firstAttemptCorrect: correct,
    incorrectAttempts: incorrect,
    hintsUsed: hints,
    completionStatus: status,
  );
}

void main() {
  group('session recorder', () {
    test('counts first-try, incorrect attempts and assistance', () {
      final SessionRecorder recorder = SessionRecorder(
        patientId: 'p1',
        gameType: GameType.memoryRecall,
        difficulty: Difficulty.easy,
        startedAt: DateTime(2026, 1, 1, 10),
        sessionId: 's1',
      );
      recorder.recordQuestion(wrongAttempts: 0, assistanceGiven: false);
      recorder.recordQuestion(wrongAttempts: 1, assistanceGiven: false);
      recorder.recordQuestion(wrongAttempts: 2, assistanceGiven: true);

      final GameSession session = recorder.build(
        completionStatus: CompletionStatus.completed,
        endedAt: DateTime(2026, 1, 1, 10, 4),
      );
      expect(session.totalQuestions, 3);
      expect(session.firstAttemptCorrect, 1);
      expect(session.incorrectAttempts, 3);
      expect(session.hintsUsed, 1);
      expect(session.durationSeconds, 240);
      expect(session.syncStatus.id, 'pending');
    });

    test('never reports a failure or negative duration', () {
      final SessionRecorder recorder = SessionRecorder(
        patientId: 'p1',
        gameType: GameType.whatsMissing,
        difficulty: Difficulty.easy,
        startedAt: DateTime(2026, 1, 1, 10),
      );
      final GameSession session = recorder.build(
        completionStatus: CompletionStatus.exitedEarly,
        endedAt: DateTime(2026, 1, 1, 9),
      );
      expect(session.durationSeconds, 0);
      expect(session.isCompleted, isFalse);
      expect(session.completionStatus, CompletionStatus.exitedEarly);
    });
  });

  group('fixed metrics', () {
    test('response accuracy is first-try over all questions', () {
      final List<GameSession> items = <GameSession>[
        session(id: 'a', start: DateTime(2026, 1, 1), correct: 4),
        session(id: 'b', start: DateTime(2026, 1, 2), correct: 2),
      ];
      expect(SessionMetrics.responseAccuracy(items), closeTo(0.6, 1e-9));
    });

    test('completion rate is completed over started', () {
      final List<GameSession> items = <GameSession>[
        session(id: 'a', start: DateTime(2026, 1, 1)),
        session(
          id: 'b',
          start: DateTime(2026, 1, 2),
          status: CompletionStatus.exitedEarly,
        ),
      ];
      expect(SessionMetrics.completionRate(items), 0.5);
    });

    test('engagement indicator follows the fixed formula', () {
      expect(
        SessionMetrics.engagementIndicator(
          sessionsLast7Days: 5,
          targetSessionsPerWeek: 5,
          completionRateLast7Days: 1,
        ),
        100,
      );
      expect(
        SessionMetrics.engagementIndicator(
          sessionsLast7Days: 0,
          targetSessionsPerWeek: 5,
          completionRateLast7Days: 0,
        ),
        0,
      );
      expect(
        SessionMetrics.engagementIndicator(
          sessionsLast7Days: 0,
          targetSessionsPerWeek: 0,
          completionRateLast7Days: 1,
        ),
        0,
      );
    });
  });

  group('daily activity series', () {
    test('returns one entry per day, oldest first, including empty days', () {
      final DateTime now = DateTime(2026, 5, 20, 18);
      final List<DailyActivity> series = dailyActivitySeries(
        <GameSession>[
          session(id: 'a', start: DateTime(2026, 5, 20, 9)),
          session(id: 'b', start: DateTime(2026, 5, 18, 9), correct: 1),
          session(id: 'c', start: DateTime(2026, 5, 18, 15), correct: 4),
          session(id: 'd', start: DateTime(2026, 4, 1, 9)),
        ],
        now: now,
      );
      expect(series, hasLength(14));
      expect(series.first.day, DateTime(2026, 5, 7));
      expect(series.last.day, DateTime(2026, 5, 20));
      expect(series.last.sessions, 1);
      expect(series[11].sessions, 2);
      expect(series[11].accuracy, 0.5);
      expect(series[10].sessions, 0);
    });

    test('summary uses the last seven days for rates', () {
      final DateTime now = DateTime(2026, 5, 20, 18);
      final PatientActivitySummary summary =
          PatientActivitySummary.compute(
            sessions: <GameSession>[
              session(
                id: 'recent',
                start: DateTime(2026, 5, 19, 9),
                correct: 4,
                total: 5,
                hints: 0,
              ),
              session(
                id: 'old',
                start: DateTime(2026, 4, 1, 9),
                correct: 0,
                total: 5,
                hints: 5,
                status: CompletionStatus.exitedEarly,
              ),
            ],
            now: now,
            targetSessionsPerWeek: 5,
          );
      expect(summary.sessionsThisWeek, 1);
      expect(summary.accuracy, 0.8);
      expect(summary.assistanceRate, 0);
      expect(summary.completionRate, 1);
      expect(summary.engagement, 52);
      expect(summary.totalSessionsLast14Days, 1);
    });
  });
}
