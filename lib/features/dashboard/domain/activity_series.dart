import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/features/games/domain/session_metrics.dart';

/// One calendar day of activity. Days with no sessions are still listed so the
/// chart shows real gaps rather than pretending activity was continuous.
class DailyActivity {
  const DailyActivity({
    required this.day,
    required this.sessions,
    required this.firstAttemptCorrect,
    required this.totalQuestions,
  });

  final DateTime day;
  final int sessions;
  final int firstAttemptCorrect;
  final int totalQuestions;

  double get accuracy {
    if (totalQuestions == 0) {
      return 0;
    }
    return (firstAttemptCorrect / totalQuestions).clamp(0.0, 1.0);
  }
}

/// Groups sessions by local calendar day, oldest first.
List<DailyActivity> dailyActivitySeries(
  Iterable<GameSession> sessions, {
  required DateTime now,
  int days = 14,
}) {
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime start = today.subtract(Duration(days: days - 1));
  final DateTime endExclusive = today.add(const Duration(days: 1));

  final Map<DateTime, List<GameSession>> grouped =
      <DateTime, List<GameSession>>{};
  for (final GameSession session in sessions) {
    if (session.startTime.isBefore(start) ||
        !session.startTime.isBefore(endExclusive)) {
      continue;
    }
    final DateTime day = DateTime(
      session.startTime.year,
      session.startTime.month,
      session.startTime.day,
    );
    grouped.putIfAbsent(day, () => <GameSession>[]).add(session);
  }

  return <DailyActivity>[
    for (int offset = 0; offset < days; offset += 1)
      _forDay(start.add(Duration(days: offset)), grouped),
  ];
}

DailyActivity _forDay(
  DateTime day,
  Map<DateTime, List<GameSession>> grouped,
) {
  final List<GameSession> items = grouped[day] ?? const <GameSession>[];
  int correct = 0;
  int questions = 0;
  for (final GameSession session in items) {
    correct += session.firstAttemptCorrect;
    questions += session.totalQuestions;
  }
  return DailyActivity(
    day: day,
    sessions: items.length,
    firstAttemptCorrect: correct,
    totalQuestions: questions,
  );
}

/// The fixed metrics shown on both dashboards. Activity only.
class PatientActivitySummary {
  const PatientActivitySummary({
    required this.sessionsThisWeek,
    required this.accuracy,
    required this.assistanceRate,
    required this.completionRate,
    required this.engagement,
    required this.last14Days,
  });

  final int sessionsThisWeek;
  final double accuracy;
  final double assistanceRate;
  final double completionRate;
  final double engagement;
  final List<DailyActivity> last14Days;

  int get totalSessionsLast14Days =>
      last14Days.fold<int>(0, (int sum, DailyActivity day) => sum + day.sessions);

  factory PatientActivitySummary.compute({
    required Iterable<GameSession> sessions,
    required DateTime now,
    required int targetSessionsPerWeek,
  }) {
    final List<GameSession> all = sessions.toList();
    final DateTime sevenDaysAgo = now.subtract(const Duration(days: 7));
    final List<GameSession> week = all
        .where(
          (GameSession session) =>
              !session.startTime.isBefore(sevenDaysAgo) &&
              !session.startTime.isAfter(now),
        )
        .toList();
    return PatientActivitySummary(
      sessionsThisWeek:
          SessionMetrics.sessionsInLastSevenDays(all, now),
      accuracy: SessionMetrics.responseAccuracy(week),
      assistanceRate: SessionMetrics.assistanceRate(week),
      completionRate: SessionMetrics.completionRate(week),
      engagement: SessionMetrics.engagementIndicator(
        sessionsLast7Days: SessionMetrics.sessionsInLastSevenDays(all, now),
        targetSessionsPerWeek: targetSessionsPerWeek,
        completionRateLast7Days: SessionMetrics.completionRate(week),
      ),
      last14Days: dailyActivitySeries(all, now: now),
    );
  }
}
