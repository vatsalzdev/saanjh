import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/data/models/photo_consent.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/session_metrics.dart';
import 'package:dementia_care/features/games/domain/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';

GameSession _session({
  required int questions,
  required int correct,
  required int hints,
  bool completed = true,
  DateTime? start,
  int durationSeconds = 120,
}) {
  return GameSession(
    sessionId: 's',
    patientId: 'p',
    gameType: GameType.memoryRecall,
    startTime: start ?? DateTime(2026, 1, 1),
    durationSeconds: durationSeconds,
    difficulty: Difficulty.easy,
    totalQuestions: questions,
    firstAttemptCorrect: correct,
    incorrectAttempts: 0,
    hintsUsed: hints,
    completionStatus: completed
        ? CompletionStatus.completed
        : CompletionStatus.exitedEarly,
  );
}

void main() {
  group('game rules', () {
    test('sorting fall durations respect the brief floors', () {
      expect(
        Difficulty.easy.sortingFallDuration.inSeconds,
        greaterThanOrEqualTo(15),
      );
      expect(
        Difficulty.medium.sortingFallDuration.inSeconds,
        greaterThanOrEqualTo(12),
      );
      expect(
        Difficulty.advanced.sortingFallDuration.inSeconds,
        greaterThanOrEqualTo(10),
      );
    });

    test('basket counts grow with difficulty', () {
      expect(Difficulty.easy.sortingBasketCount, 2);
      expect(Difficulty.medium.sortingBasketCount, 3);
      expect(Difficulty.advanced.sortingBasketCount, 4);
    });

    test('game and difficulty IDs round-trip', () {
      for (final GameType type in GameType.values) {
        expect(GameType.fromId(type.id), type);
      }
      for (final Difficulty difficulty in Difficulty.values) {
        expect(Difficulty.fromId(difficulty.id), difficulty);
      }
      for (final CompletionStatus status in CompletionStatus.values) {
        expect(CompletionStatus.fromId(status.id), status);
      }
    });

    test('unknown IDs fall back safely instead of throwing', () {
      expect(GameType.fromId('nope'), GameType.memoryRecall);
      expect(Difficulty.fromId('nope'), Difficulty.easy);
      expect(SyncStatus.fromId('nope'), SyncStatus.pending);
    });
  });

  group('metrics', () {
    test('response accuracy pools questions across sessions', () {
      final List<GameSession> sessions = <GameSession>[
        _session(questions: 5, correct: 4, hints: 1),
        _session(questions: 5, correct: 1, hints: 4),
      ];
      expect(SessionMetrics.responseAccuracy(sessions), closeTo(0.5, 0.0001));
    });

    test('assistance rate pools hints across sessions', () {
      final List<GameSession> sessions = <GameSession>[
        _session(questions: 4, correct: 4, hints: 1),
        _session(questions: 4, correct: 4, hints: 3),
      ];
      expect(SessionMetrics.assistanceRate(sessions), closeTo(0.5, 0.0001));
    });

    test('completion rate counts early exits but never "fails" them', () {
      final List<GameSession> sessions = <GameSession>[
        _session(questions: 5, correct: 5, hints: 0),
        _session(questions: 5, correct: 2, hints: 0, completed: false),
      ];
      expect(SessionMetrics.completionRate(sessions), closeTo(0.5, 0.0001));
    });

    test('empty input returns zero, not NaN', () {
      expect(SessionMetrics.responseAccuracy(const <GameSession>[]), 0);
      expect(SessionMetrics.assistanceRate(const <GameSession>[]), 0);
      expect(SessionMetrics.completionRate(const <GameSession>[]), 0);
      expect(SessionMetrics.averageDurationSeconds(const <GameSession>[]), 0);
    });

    test('last seven days window is inclusive and excludes the future', () {
      final DateTime now = DateTime(2026, 6, 15, 12);
      final List<GameSession> sessions = <GameSession>[
        _session(
          questions: 5,
          correct: 5,
          hints: 0,
          start: now.subtract(const Duration(days: 7)),
        ),
        _session(
          questions: 5,
          correct: 5,
          hints: 0,
          start: now.subtract(const Duration(days: 2)),
        ),
        _session(
          questions: 5,
          correct: 5,
          hints: 0,
          start: now.add(const Duration(hours: 1)),
        ),
        _session(
          questions: 5,
          correct: 5,
          hints: 0,
          start: now.subtract(const Duration(days: 8)),
        ),
      ];
      expect(SessionMetrics.sessionsInLastSevenDays(sessions, now), 2);
    });

    test('engagement indicator follows the fixed formula', () {
      // 4 of 5 sessions = 0.8 frequency, 0.5 completion.
      final double value = SessionMetrics.engagementIndicator(
        sessionsLast7Days: 4,
        targetSessionsPerWeek: 5,
        completionRateLast7Days: 0.5,
      );
      expect(value, closeTo(60 * 0.8 + 40 * 0.5, 0.0001));
    });

    test('engagement indicator is clamped to 0..100', () {
      expect(
        SessionMetrics.engagementIndicator(
          sessionsLast7Days: 50,
          targetSessionsPerWeek: 5,
          completionRateLast7Days: 1,
        ),
        100,
      );
      expect(
        SessionMetrics.engagementIndicator(
          sessionsLast7Days: 0,
          targetSessionsPerWeek: 0,
          completionRateLast7Days: 0,
        ),
        0,
      );
    });
  });

  group('consent and family', () {
    PhotoConsent consent({bool patient = true, bool pictured = true}) {
      return PhotoConsent(
        recordedAt: DateTime(2026, 1, 1),
        recordedByName: 'Anita',
        patientOrGuardianConfirmed: patient,
        personPicturedConfirmed: pictured,
      );
    }

    test('a photo is shown only with both confirmations', () {
      FamilyMember member(PhotoConsent? value) => FamilyMember(
        id: 'f',
        patientId: 'p',
        name: 'Priya',
        relationship: Relationship.daughter,
        photoAssetPath: 'assets/images/family/portrait_daughter.png',
        consent: value,
      );

      expect(member(consent()).canShowPhoto, isTrue);
      expect(member(consent(patient: false)).canShowPhoto, isFalse);
      expect(member(consent(pictured: false)).canShowPhoto, isFalse);
      expect(member(null).canShowPhoto, isFalse);
    });

    test('clearing a photo drops both paths', () {
      const FamilyMember member = FamilyMember(
        id: 'f',
        patientId: 'p',
        name: 'Priya',
        relationship: Relationship.daughter,
        photoAssetPath: 'a.png',
        photoStoragePath: 'b.png',
      );
      final FamilyMember cleared = member.copyWith(clearPhoto: true);
      expect(cleared.photoAssetPath, isNull);
      expect(cleared.photoStoragePath, isNull);
      expect(cleared.hasPhoto, isFalse);
    });
  });

  group('serialization', () {
    test('a session survives a JSON round-trip', () {
      final GameSession original = _session(
        questions: 5,
        correct: 3,
        hints: 2,
      ).copyWith(syncStatus: SyncStatus.failed);
      final GameSession copy = GameSession.fromJson(original.toJson());
      expect(copy.sessionId, original.sessionId);
      expect(copy.gameType, original.gameType);
      expect(copy.syncStatus, SyncStatus.failed);
      expect(copy.totalQuestions, original.totalQuestions);
      expect(copy.firstAttemptCorrect, original.firstAttemptCorrect);
    });

    test('settings survive a JSON round-trip, including all games', () {
      const CareSettings original = CareSettings(
        patientId: 'p',
        games: <GameType, GameSettings>{
          GameType.memoryRecall: GameSettings(
            gameType: GameType.memoryRecall,
            difficulty: Difficulty.medium,
            questionsPerSession: 4,
          ),
          GameType.whereDoesItBelong: GameSettings(
            gameType: GameType.whereDoesItBelong,
            difficulty: Difficulty.advanced,
            questionsPerSession: 9,
          ),
        },
        stillMode: true,
      );
      final CareSettings copy = CareSettings.fromJson(original.toJson());
      expect(copy.games.length, 2);
      expect(
        copy.settingsFor(GameType.memoryRecall).difficulty,
        Difficulty.medium,
      );
      expect(copy.settingsFor(GameType.whereDoesItBelong).questionsPerSession, 9);
      expect(copy.stillMode, isTrue);
    });

    test('patient age handles a birthday not yet reached', () {
      final Patient patient = Patient(
        id: 'p',
        name: 'Meera',
        dateOfBirth: DateTime(1947, 4, 12),
      );
      expect(patient.ageAt(DateTime(2026, 4, 11)), 78);
      expect(patient.ageAt(DateTime(2026, 4, 12)), 79);
      expect(patient.ageAt(DateTime(2026, 4, 13)), 79);
    });
  });
}
