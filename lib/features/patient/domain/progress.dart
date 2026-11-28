import 'package:dementia_care/data/models/game_session.dart';

DateTime _day(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime _startOfWeek(DateTime value) =>
    _day(value).subtract(Duration(days: value.weekday - 1));

String _dateKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

/// Stable local-date label used by calendar keys and exported aggregates.
String progressDateKey(DateTime day) => _dateKey(_day(day));

double? _averageScore(List<GameSession> sessions) {
  if (sessions.isEmpty) {
    return null;
  }
  final double total = sessions.fold<double>(
    0,
    (double sum, GameSession session) => sum + session.responseAccuracy,
  );
  return (total / sessions.length * 100).round().toDouble();
}

Map<DateTime, List<GameSession>> _byDay(Iterable<GameSession> sessions) {
  final Map<DateTime, List<GameSession>> result = <DateTime, List<GameSession>>{};
  for (final GameSession session in sessions) {
    result
        .putIfAbsent(_day(session.startTime), () => <GameSession>[])
        .add(session);
  }
  return result;
}

/// One calendar day of play. Days with no sessions are still listed so the
/// chart shows real gaps instead of pretending activity was continuous.
class DailyProgress {
  const DailyProgress({
    required this.day,
    required this.sessions,
    required this.averageScore,
  });

  final DateTime day;
  final int sessions;
  final double? averageScore;

  Map<String, Object?> toJson() => <String, Object?>{
        'date': progressDateKey(day),
        'sessions': sessions,
        'accuracyPercent': averageScore?.round(),
      };
}

/// One Monday-to-Sunday aggregate for doctor review.
class WeeklyProgress {
  const WeeklyProgress({
    required this.start,
    required this.end,
    required this.sessions,
    required this.averageScore,
  });

  final DateTime start;
  final DateTime end;
  final int sessions;
  final double? averageScore;

  Map<String, Object?> toJson() => <String, Object?>{
        'startDate': progressDateKey(start),
        'endDate': progressDateKey(end),
        'sessions': sessions,
        'accuracyPercent': averageScore?.round(),
      };
}

class ProgressSnapshot {
  const ProgressSnapshot({
    required this.today,
    required this.yesterday,
    required this.streak,
    required this.lastSevenDays,
    required this.currentMonth,
    required this.thisWeek,
    required this.weekSessions,
    required this.weekAverageScore,
  });

  final DailyProgress today;
  final DailyProgress yesterday;
  final int streak;
  final List<DailyProgress> lastSevenDays;
  final List<DailyProgress> currentMonth;
  final List<DailyProgress> thisWeek;
  final int weekSessions;
  final double? weekAverageScore;

  bool get playedToday => today.sessions > 0;
}

/// Consecutive calendar days with at least one session. An unplayed today
/// does not break the streak until tomorrow; an unplayed yesterday ends it.
ProgressSnapshot buildProgressSnapshot(
  Iterable<GameSession> sessions, {
  required DateTime now,
}) {
  final DateTime today = _day(now);
  final DateTime yesterday = today.subtract(const Duration(days: 1));
  final Map<DateTime, List<GameSession>> byDay = _byDay(sessions);

  DailyProgress dayProgress(DateTime day) {
    final List<GameSession> daySessions = byDay[day] ?? const <GameSession>[];
    return DailyProgress(
      day: day,
      sessions: daySessions.length,
      averageScore: _averageScore(daySessions),
    );
  }

  DateTime cursor = byDay.containsKey(today) ? today : yesterday;
  int streak = 0;
  while (byDay.containsKey(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  final DateTime weekStart = _startOfWeek(today);
  final DateTime weekEnd = weekStart.add(const Duration(days: 6));
  final List<GameSession> weekSessions = sessions
      .where((GameSession session) {
        final DateTime start = _day(session.startTime);
        return !start.isBefore(weekStart) && !start.isAfter(weekEnd);
      })
      .toList();

  final DateTime monthStart = DateTime(today.year, today.month, 1);
  final DateTime monthEnd = DateTime(today.year, today.month + 1, 0);

  return ProgressSnapshot(
    today: dayProgress(today),
    yesterday: dayProgress(yesterday),
    streak: streak,
    lastSevenDays: <DailyProgress>[
      for (int offset = 6; offset >= 0; offset--)
        dayProgress(today.subtract(Duration(days: offset))),
    ],
    currentMonth: <DailyProgress>[
      for (int offset = 0;
          offset <= monthEnd.difference(monthStart).inDays;
          offset++)
        dayProgress(monthStart.add(Duration(days: offset))),
    ],
    thisWeek: <DailyProgress>[
      for (int offset = 0; offset < 7; offset++)
        dayProgress(weekStart.add(Duration(days: offset))),
    ],
    weekSessions: weekSessions.length,
    weekAverageScore: _averageScore(weekSessions),
  );
}

/// Played days only, oldest first, for doctor-facing exports.
List<DailyProgress> buildDailyAggregates(Iterable<GameSession> sessions) {
  final Map<DateTime, List<GameSession>> byDay = _byDay(sessions);
  final List<DateTime> days = byDay.keys.toList()..sort();
  return <DailyProgress>[
    for (final DateTime day in days)
      DailyProgress(
        day: day,
        sessions: byDay[day]!.length,
        averageScore: _averageScore(byDay[day]!),
      ),
  ];
}

/// Played weeks only, oldest first, for doctor-facing exports.
List<WeeklyProgress> buildWeeklyAggregates(Iterable<GameSession> sessions) {
  final Map<DateTime, List<GameSession>> byWeek =
      <DateTime, List<GameSession>>{};
  for (final GameSession session in sessions) {
    byWeek
        .putIfAbsent(_startOfWeek(session.startTime), () => <GameSession>[])
        .add(session);
  }
  final List<DateTime> starts = byWeek.keys.toList()..sort();
  return <WeeklyProgress>[
    for (final DateTime start in starts)
      WeeklyProgress(
        start: start,
        end: start.add(const Duration(days: 6)),
        sessions: byWeek[start]!.length,
        averageScore: _averageScore(byWeek[start]!),
      ),
  ];
}
