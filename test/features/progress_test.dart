import 'dart:convert';

import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/sync_status.dart';
import 'package:dementia_care/features/patient/application/export_data.dart';
import 'package:dementia_care/features/patient/domain/progress.dart';
import 'package:flutter_test/flutter_test.dart';

GameSession _session(
  String id,
  DateTime start, {
  int correct = 1,
  int total = 2,
}) {
  return GameSession(
    sessionId: id,
    patientId: 'patient-meera',
    gameType: GameType.memoryRecall,
    startTime: start,
    endTime: start.add(const Duration(minutes: 5)),
    durationSeconds: 300,
    difficulty: Difficulty.easy,
    totalQuestions: total,
    firstAttemptCorrect: correct,
    incorrectAttempts: total - correct,
    hintsUsed: 0,
    completionStatus: CompletionStatus.completed,
    syncStatus: SyncStatus.pending,
  );
}

void main() {
  final DateTime now = DateTime(2026, 11, 28, 10);
  final DateTime today = DateTime(2026, 11, 28, 9);
  final DateTime yesterday = DateTime(2026, 11, 27, 9);

  test('a three-day streak counts today', () {
    final ProgressSnapshot progress = buildProgressSnapshot(
      <GameSession>[
        _session('a', today),
        _session('b', yesterday),
        _session('c', yesterday.subtract(const Duration(days: 1))),
      ],
      now: now,
    );

    expect(progress.streak, 3);
    expect(progress.playedToday, isTrue);
  });

  test('an unplayed today prompts gently without ending the streak', () {
    final ProgressSnapshot progress = buildProgressSnapshot(
      <GameSession>[
        _session('a', yesterday),
        _session('b', yesterday.subtract(const Duration(days: 1))),
        _session('c', yesterday.subtract(const Duration(days: 2))),
      ],
      now: now,
    );

    expect(progress.streak, 3);
    expect(progress.playedToday, isFalse);
  });

  test('a gap on yesterday ends the streak', () {
    final ProgressSnapshot progress = buildProgressSnapshot(
      <GameSession>[
        _session('a', yesterday.subtract(const Duration(days: 2))),
      ],
      now: now,
    );

    expect(progress.streak, 0);
    expect(progress.today.sessions, 0);
  });

  test('today and yesterday scores are averaged separately', () {
    final ProgressSnapshot progress = buildProgressSnapshot(
      <GameSession>[
        _session('a', today, correct: 1, total: 2),
        _session('b', today, correct: 1, total: 2),
        _session('c', yesterday, correct: 3, total: 4),
      ],
      now: now,
    );

    expect(progress.today.sessions, 2);
    expect(progress.today.averageScore, 50);
    expect(progress.yesterday.averageScore, 75);
    expect(progress.currentMonth, hasLength(30));
    expect(progress.currentMonth.first.day, DateTime(2026, 11, 1));
    expect(progress.thisWeek, hasLength(7));
    expect(progress.weekSessions, 3);
    expect(progress.weekAverageScore, 58);
  });

  test('the seven-day chart keeps empty days', () {
    final ProgressSnapshot progress = buildProgressSnapshot(
      <GameSession>[_session('a', today)],
      now: now,
    );

    expect(progress.lastSevenDays, hasLength(7));
    expect(progress.lastSevenDays.last.sessions, 1);
    expect(
      progress.lastSevenDays.take(6).every((DailyProgress day) => day.sessions == 0),
      isTrue,
    );
  });

  test('the report states a twenty point gain in plain language', () {
    final List<GameSession> sessions = <GameSession>[
      for (int day = 0; day < 5; day += 1)
        _session(
          'recent-$day',
          today.subtract(Duration(days: day)),
          correct: 4,
          total: 5,
        ),
      for (int day = 7; day < 12; day += 1)
        _session(
          'previous-$day',
          today.subtract(Duration(days: day)),
          correct: 3,
          total: 5,
        ),
    ];

    final String summary = encodeExportSummaryCsv(sessions, now: now);
    expect(summary, contains('+20% improvement in average accuracy'));

    final Map<String, Object?> json =
        jsonDecode(encodeExportJson(sessions, now: now)) as Map<String, Object?>;
    final Map<String, Object?> insights =
        json['clinicalInsights'] as Map<String, Object?>;
    expect(insights['accuracyChangePercent'], closeTo(20, 0.001));
    expect(insights['mostPlayedGame'], 'memory_recall');
    expect(insights['averageSessionMinutes'], closeTo(5, 0.001));
  });

  test('export writes both formats with the session fields intact', () {
    final List<GameSession> sessions = <GameSession>[_session('a', today)];
    final Map<String, Object?> json =
        jsonDecode(encodeExportJson(sessions, now: now)) as Map<String, Object?>;
    expect(json['schemaVersion'], 1);
    expect((json['sessions'] as List<Object?>).single, isA<Map<String, Object?>>());
    final Map<String, Object?> aggregates =
        json['aggregates'] as Map<String, Object?>;
    final Map<String, Object?> daily =
        (aggregates['daily'] as List<Object?>).single as Map<String, Object?>;
    expect(daily['date'], '2026-11-28');
    expect(daily['sessions'], 1);
    expect(daily['accuracyPercent'], 50);
    final Map<String, Object?> weekly =
        (aggregates['weekly'] as List<Object?>).single as Map<String, Object?>;
    expect(weekly['startDate'], '2026-11-23');
    expect(weekly['endDate'], '2026-11-29');
    expect(weekly['accuracyPercent'], 50);
    final Map<String, Object?> insights =
        json['clinicalInsights'] as Map<String, Object?>;
    expect(insights['accuracyChangeLabel'], isA<String>());

    final String csv = encodeExportCsv(sessions);
    expect(csv.split('\n').first, startsWith('sessionId,patientId,gameType'));
    expect(csv, contains('"memory_recall"'));

    final String summary = encodeExportSummaryCsv(sessions, now: now);
    final List<String> summaryLines = summary.split('\n');
    expect(summaryLines.first, '"Clinical Insights"');
    expect(summaryLines[1], contains('Activity data only'));
    expect(summaryLines[2], startsWith('period,startDate,endDate'));
    expect(summary, contains('"daily","2026-11-28","2026-11-28","1","50"'));
    expect(summary, contains('"weekly","2026-11-23","2026-11-29","1","50"'));
  });
}
