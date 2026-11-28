import 'dart:convert';
import 'dart:io';

import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/data/repositories/session_repository.dart';
import 'package:dementia_care/features/patient/application/insights_engine.dart';
import 'package:dementia_care/features/patient/domain/progress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

String encodeExportJson(List<GameSession> sessions, {DateTime? now}) {
  final PatientInsights insights = InsightsEngine.analyze(sessions, now: now);
  return jsonEncode(<String, Object>{
    'schemaVersion': 1,
    'sessions': sessions
        .map((GameSession session) => session.toJson())
        .toList(growable: false),
    'aggregates': <String, Object>{
      'daily': buildDailyAggregates(sessions)
          .map((DailyProgress day) => day.toJson())
          .toList(growable: false),
      'weekly': buildWeeklyAggregates(sessions)
          .map((WeeklyProgress week) => week.toJson())
          .toList(growable: false),
    },
    'clinicalInsights': insights.toJson(),
  });
}

String _csvCell(Object? value) {
  final String text = value?.toString() ?? '';
  return '"${text.replaceAll('"', '""')}"';
}

String encodeExportCsv(List<GameSession> sessions) {
  const List<String> columns = <String>[
    'sessionId',
    'patientId',
    'gameType',
    'startTime',
    'endTime',
    'durationSeconds',
    'difficulty',
    'totalQuestions',
    'firstAttemptCorrect',
    'incorrectAttempts',
    'hintsUsed',
    'completionStatus',
    'syncStatus',
  ];
  final StringBuffer buffer = StringBuffer(columns.join(','))
    ..write('\n');
  for (final GameSession session in sessions) {
    final Map<String, Object?> json = session.toJson();
    buffer.writeln(columns.map((String key) => _csvCell(json[key])).join(','));
  }
  return buffer.toString();
}

String encodeExportSummaryCsv(List<GameSession> sessions, {DateTime? now}) {
  final PatientInsights insights = InsightsEngine.analyze(sessions, now: now);
  final StringBuffer buffer = StringBuffer()
    ..writeln(_csvCell('Clinical Insights'))
    ..writeln(_csvCell(insights.summary))
    ..write('period,startDate,endDate,sessions,accuracyPercent\n');
  for (final DailyProgress day in buildDailyAggregates(sessions)) {
    final Map<String, Object?> json = day.toJson();
    final List<Object?> row = <Object?>[
      'daily',
      json['date'],
      json['date'],
      json['sessions'],
      json['accuracyPercent'],
    ];
    buffer.writeln(row.map(_csvCell).join(','));
  }
  for (final WeeklyProgress week in buildWeeklyAggregates(sessions)) {
    final Map<String, Object?> json = week.toJson();
    final List<Object?> row = <Object?>[
      'weekly',
      json['startDate'],
      json['endDate'],
      json['sessions'],
      json['accuracyPercent'],
    ];
    buffer.writeln(row.map(_csvCell).join(','));
  }
  return buffer.toString();
}

/// Writes both formats to the app's temp directory and opens the native share
/// sheet. Nothing leaves the device until the person chooses a destination.
class ExportDataService {
  const ExportDataService(this._repository);

  final SessionRepository _repository;

  Future<void> share(String patientId) async {
    final List<GameSession> sessions =
        await _repository.getSessionsForPatient(patientId);
    final Directory directory = await getTemporaryDirectory();
    final int stamp = DateTime.now().microsecondsSinceEpoch;
    final File jsonFile = File('${directory.path}/saanjh-activities-$stamp.json')
      ..writeAsString(encodeExportJson(sessions));
    final File csvFile = File('${directory.path}/saanjh-activities-$stamp.csv')
      ..writeAsString(encodeExportCsv(sessions));
    final File summaryFile =
        File('${directory.path}/saanjh-summary-$stamp.csv')
          ..writeAsString(encodeExportSummaryCsv(sessions));
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[
          XFile(jsonFile.path),
          XFile(csvFile.path),
          XFile(summaryFile.path),
        ],
        subject: 'Saanjh activity export',
      ),
    );
  }
}

final exportDataServiceProvider = Provider<ExportDataService>(
  (Ref ref) => ExportDataService(ref.watch(sessionRepositoryProvider)),
);
