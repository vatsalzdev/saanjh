import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';

/// Activity summaries for an exported report.
///
/// Every value describes game play only. It is not a clinical assessment.
class PatientInsights {
  const PatientInsights({
    required this.last7DaysSessions,
    required this.last7DaysAccuracyPercent,
    required this.previous7DaysSessions,
    required this.previous7DaysAccuracyPercent,
    required this.accuracyChangePercent,
    required this.mostPlayedGame,
    required this.bestPerformingGame,
    required this.averageSessionMinutes,
  });

  final int last7DaysSessions;
  final double last7DaysAccuracyPercent;
  final int previous7DaysSessions;
  final double previous7DaysAccuracyPercent;

  /// Difference in percentage points, not a ratio.
  final double accuracyChangePercent;
  final GameType? mostPlayedGame;
  final GameType? bestPerformingGame;
  final double averageSessionMinutes;

  String get accuracyChangeLabel {
    final int change = accuracyChangePercent.round();
    if (change == 0) {
      return 'No change in average accuracy';
    }
    if (change > 0) {
      return '+$change% improvement in average accuracy';
    }
    return '$change% change in average accuracy';
  }

  String get summary {
    final StringBuffer text = StringBuffer(accuracyChangeLabel)
      ..write('. Last 7 days: ')
      ..write(last7DaysSessions)
      ..write(' sessions. Previous 7 days: ')
      ..write(previous7DaysSessions)
      ..write(' sessions.');
    if (mostPlayedGame != null) {
      text
        ..write(' Most played: ')
        ..write(_gameLabel(mostPlayedGame!))
        ..write('.');
    }
    if (bestPerformingGame != null) {
      text
        ..write(' Highest average accuracy: ')
        ..write(_gameLabel(bestPerformingGame!))
        ..write('.');
    }
    text
      ..write(' Average session time: ')
      ..write(averageSessionMinutes.toStringAsFixed(1))
      ..write(' minutes. Activity data only; not a clinical assessment.');
    return text.toString();
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'last7Days': <String, Object?>{
          'sessions': last7DaysSessions,
          'averageAccuracyPercent': last7DaysAccuracyPercent,
        },
        'previous7Days': <String, Object?>{
          'sessions': previous7DaysSessions,
          'averageAccuracyPercent': previous7DaysAccuracyPercent,
        },
        'accuracyChangePercent': accuracyChangePercent,
        'accuracyChangeLabel': accuracyChangeLabel,
        'mostPlayedGame': mostPlayedGame?.id,
        'bestPerformingGame': bestPerformingGame?.id,
        'averageSessionMinutes': averageSessionMinutes,
        'summary': summary,
      };
}

String _gameLabel(GameType type) => switch (type) {
      GameType.memoryRecall => 'Memory Recall',
      GameType.whoIsThis => 'Who Is This',
      GameType.whatsMissing => 'What’s Missing',
      GameType.whereDoesItBelong => 'Where Does It Belong',
      GameType.oddOneOut => 'Odd One Out',
    };

/// Pure, calendar-day aligned summaries. Both windows include their start date
/// and exclude their end date, so no session is counted twice.
abstract final class InsightsEngine {
  static PatientInsights analyze(
    Iterable<GameSession> sessions, {
    DateTime? now,
  }) {
    final DateTime nowValue = now ?? DateTime.now();
    final DateTime today = DateTime(
      nowValue.year,
      nowValue.month,
      nowValue.day,
    );
    final DateTime recentStart = today.subtract(const Duration(days: 6));
    final DateTime previousStart = recentStart.subtract(const Duration(days: 7));
    final DateTime tomorrow = today.add(const Duration(days: 1));

    final List<GameSession> all = sessions.toList(growable: false);
    final List<GameSession> recent = _inWindow(all, recentStart, tomorrow);
    final List<GameSession> previous = _inWindow(all, previousStart, recentStart);
    final double recentAccuracy = _averageAccuracyPercent(recent);
    final double previousAccuracy = _averageAccuracyPercent(previous);
    final double totalSeconds = all.fold<double>(
      0,
      (double sum, GameSession session) => sum + session.durationSeconds,
    );

    return PatientInsights(
      last7DaysSessions: recent.length,
      last7DaysAccuracyPercent: recentAccuracy,
      previous7DaysSessions: previous.length,
      previous7DaysAccuracyPercent: previousAccuracy,
      accuracyChangePercent: recentAccuracy - previousAccuracy,
      mostPlayedGame: _mostPlayed(all),
      bestPerformingGame: _bestPerforming(all),
      averageSessionMinutes:
          all.isEmpty ? 0 : (totalSeconds / all.length) / 60,
    );
  }

  static List<GameSession> _inWindow(
    List<GameSession> sessions,
    DateTime start,
    DateTime end,
  ) {
    return sessions
        .where(
          (GameSession session) =>
              !session.startTime.isBefore(start) &&
              session.startTime.isBefore(end),
        )
        .toList(growable: false);
  }

  static double _averageAccuracyPercent(List<GameSession> sessions) {
    if (sessions.isEmpty) {
      return 0;
    }
    final double total = sessions.fold<double>(
      0,
      (double sum, GameSession session) => sum + session.responseAccuracy,
    );
    return (total / sessions.length) * 100;
  }

  static GameType? _mostPlayed(List<GameSession> sessions) {
    if (sessions.isEmpty) {
      return null;
    }
    final Map<GameType, int> counts = <GameType, int>{
      for (final GameType type in GameType.values) type: 0,
    };
    for (final GameSession session in sessions) {
      counts[session.gameType] = (counts[session.gameType] ?? 0) + 1;
    }
    return _leading(counts, (int value) => value.toDouble());
  }

  static GameType? _bestPerforming(List<GameSession> sessions) {
    if (sessions.isEmpty) {
      return null;
    }
    final Map<GameType, List<GameSession>> byType =
        <GameType, List<GameSession>>{
      for (final GameType type in GameType.values) type: <GameSession>[],
    };
    for (final GameSession session in sessions) {
      byType[session.gameType]!.add(session);
    }
    return _leading(
      byType,
      (List<GameSession> games) => _averageAccuracyPercent(games),
    );
  }

  static GameType? _leading<T>(
    Map<GameType, T> values,
    double Function(T value) score,
  ) {
    GameType? leading;
    double best = -1;
    for (final GameType type in GameType.values) {
      final double value = score(values[type] as T);
      if (value > best) {
        leading = type;
        best = value;
      }
    }
    return leading;
  }
}
