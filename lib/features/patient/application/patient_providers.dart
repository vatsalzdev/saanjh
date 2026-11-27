import 'package:dementia_care/core/auth/app_session.dart';
import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/models/alert_record.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/models/observation.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final demoPatientProvider = FutureProvider<Patient?>((ref) {
  final AppSession session = ref.watch(sessionControllerProvider);
  if (!session.isPatient) {
    return null;
  }
  return ref.watch(patientRepositoryProvider).getPatient(samplePatientMeeraId);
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

final patientObservationsProvider =
    StreamProvider.family<List<Observation>, String>((ref, patientId) async* {
      try {
        yield* ref.watch(observationRepositoryProvider).watchObservations(patientId);
      } on UnauthorizedDataAccessException {
        yield const <Observation>[];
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
