import 'package:dementia_care/data/models/game_session.dart';

/// Metric definitions shared by the caregiver and doctor dashboards.
///
/// All values describe game activity only. They are not clinical scores and
/// must never be described as measuring memory or cognition.
abstract final class SessionMetrics {
  /// First-attempt correct answers divided by all questions asked.
  static double responseAccuracy(Iterable<GameSession> sessions) {
    int correct = 0;
    int questions = 0;
    for (final GameSession session in sessions) {
      correct += session.firstAttemptCorrect;
      questions += session.totalQuestions;
    }
    if (questions == 0) {
      return 0;
    }
    return (correct / questions).clamp(0.0, 1.0);
  }

  /// Hints used divided by all questions asked.
  static double assistanceRate(Iterable<GameSession> sessions) {
    int hints = 0;
    int questions = 0;
    for (final GameSession session in sessions) {
      hints += session.hintsUsed;
      questions += session.totalQuestions;
    }
    if (questions == 0) {
      return 0;
    }
    return (hints / questions).clamp(0.0, 1.0);
  }

  /// Completed sessions divided by started sessions.
  static double completionRate(Iterable<GameSession> sessions) {
    int started = 0;
    int completed = 0;
    for (final GameSession session in sessions) {
      started += 1;
      if (session.isCompleted) {
        completed += 1;
      }
    }
    if (started == 0) {
      return 0;
    }
    return completed / started;
  }

  static double averageDurationSeconds(Iterable<GameSession> sessions) {
    int total = 0;
    int count = 0;
    for (final GameSession session in sessions) {
      total += session.durationSeconds;
      count += 1;
    }
    if (count == 0) {
      return 0;
    }
    return total / count;
  }

  /// Sessions that started on or after [now] minus seven days.
  static int sessionsInLastSevenDays(
    Iterable<GameSession> sessions,
    DateTime now,
  ) {
    final DateTime cutoff = now.subtract(const Duration(days: 7));
    return sessions
        .where(
          (GameSession session) =>
              !session.startTime.isBefore(cutoff) &&
              !session.startTime.isAfter(now),
        )
        .length;
  }

  /// Engagement Indicator, 0–100.
  ///
  /// 60 × min(sessions in the last 7 days ÷ target sessions per week, 1)
  /// + 40 × completion rate in the last 7 days.
  static double engagementIndicator({
    required int sessionsLast7Days,
    required int targetSessionsPerWeek,
    required double completionRateLast7Days,
  }) {
    if (targetSessionsPerWeek <= 0) {
      return 0;
    }
    final double frequency = (sessionsLast7Days / targetSessionsPerWeek).clamp(
      0.0,
      1.0,
    );
    final double completion = completionRateLast7Days.clamp(0.0, 1.0);
    return (60 * frequency + 40 * completion).clamp(0.0, 100.0);
  }
}
