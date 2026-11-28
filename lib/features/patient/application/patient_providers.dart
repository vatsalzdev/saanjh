import 'package:dementia_care/core/auth/app_session.dart';
import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/models/alert_record.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/features/patient/domain/progress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final demoPatientProvider = FutureProvider<Patient?>((ref) {
  final AppSession session = ref.watch(sessionControllerProvider);
  final String? patientId = session.patientId;
  if (!session.isPatient || patientId == null) {
    return null;
  }
  return ref.watch(patientRepositoryProvider).getPatient(patientId);
});

final patientProvider = FutureProvider.family<Patient?, String>(
  (ref, patientId) async {
    try {
      return await ref.watch(patientRepositoryProvider).getPatient(patientId);
    } on UnauthorizedDataAccessException {
      return null;
    }
  },
);

final patientSettingsProvider = FutureProvider.family<CareSettings, String>(
  (ref, patientId) async {
    try {
      return await ref.watch(settingsRepositoryProvider).getSettings(patientId);
    } on UnauthorizedDataAccessException {
      return CareSettings.defaults(patientId);
    }
  },
);

final lastSessionProvider = FutureProvider.family<GameSession?, String>(
  (ref, patientId) async {
    try {
      return await ref.watch(sessionRepositoryProvider).getLastSession(patientId);
    } on UnauthorizedDataAccessException {
      return null;
    }
  },
);

final patientSessionsProvider = StreamProvider.family<List<GameSession>, String>(
  (ref, patientId) async* {
    try {
      yield* ref.watch(sessionRepositoryProvider).watchSessionsForPatient(patientId);
    } on UnauthorizedDataAccessException {
      yield const <GameSession>[];
    }
  },
);

/// Live so the calendar and stats update after a session is saved.
final progressProvider = StreamProvider<ProgressSnapshot>((ref) async* {
  final String? patientId = ref.watch(sessionControllerProvider).patientId;
  if (patientId == null) {
    yield buildProgressSnapshot(const <GameSession>[], now: DateTime.now());
    return;
  }
  try {
    await for (final List<GameSession> sessions in ref
        .watch(sessionRepositoryProvider)
        .watchSessionsForPatient(patientId)) {
      yield buildProgressSnapshot(sessions, now: DateTime.now());
    }
  } on UnauthorizedDataAccessException {
    yield buildProgressSnapshot(const <GameSession>[], now: DateTime.now());
  }
});

final patientAlertsProvider = StreamProvider.family<List<AlertRecord>, String>(
  (ref, patientId) async* {
    try {
      yield* ref.watch(alertRepositoryProvider).watchAlerts(patientId);
    } on UnauthorizedDataAccessException {
      yield const <AlertRecord>[];
    }
  },
);
