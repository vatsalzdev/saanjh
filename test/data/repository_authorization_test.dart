import 'package:dementia_care/core/auth/app_session.dart';
import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/data/auth/authorization_provider.dart';
import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/local/sqlite_alert_repository.dart';
import 'package:dementia_care/data/local/sqlite_family_repository.dart';
import 'package:dementia_care/data/local/sqlite_observation_repository.dart';
import 'package:dementia_care/data/local/sqlite_patient_repository.dart';
import 'package:dementia_care/data/local/sqlite_session_repository.dart';
import 'package:dementia_care/data/local/sqlite_settings_repository.dart';
import 'package:dementia_care/data/models/alert_record.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/models/observation.dart';
import 'package:dementia_care/data/models/photo_consent.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/sync_status.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late SampleData sample;

  DataAuthorizer authFor(DataActor actor) => DataAuthorizer(
        actorLookup: () => actor,
        canAccessAssignedPatient: (String patientId, DataActor a) async {
          if (a.role == null) return false;
          final row = await (db.select(db.patientAssignments)
                ..where((t) =>
                    t.patientId.equals(patientId) &
                    t.userId.equals(a.userId) &
                    t.role.equals(a.role!.id)))
              .getSingleOrNull();
          return row != null;
        },
      );

  setUp(() async {
    sample = SampleData.create(now: DateTime(2026, 5, 20, 12));
    db = AppDatabase(NativeDatabase.memory());
    await db.seedIfEmpty(sample);
  });

  tearDown(() async => db.close());

  group('repository authorization', () {
    test('authorized caregiver can access assigned patient', () async {
      final repo = SqlitePatientRepository(
        db,
        authFor(const DataActor.user(userId: sampleCaregiverId, role: UserRole.caregiver)),
      );
      final patient = await repo.getPatient(samplePatientMeeraId);
      expect(patient?.id, samplePatientMeeraId);
    });

    test('unauthorized caregiver cannot access unassigned patient', () async {
      final repo = SqlitePatientRepository(
        db,
        authFor(const DataActor.user(userId: sampleCaregiverId, role: UserRole.caregiver)),
      );
      await expectLater(
        repo.getPatient(samplePatientKamlaId),
        throwsA(isA<UnauthorizedDataAccessException>()),
      );
    });

    test('authorized doctor can access assigned patient', () async {
      final repo = SqlitePatientRepository(
        db,
        authFor(const DataActor.user(userId: sampleDoctorId, role: UserRole.doctor)),
      );
      final patient = await repo.getPatient(samplePatientMeeraId);
      expect(patient?.id, samplePatientMeeraId);
    });

    test('unauthorized doctor cannot access unassigned patient', () async {
      final repo = SqlitePatientRepository(
        db,
        authFor(const DataActor.user(userId: sampleDoctorId, role: UserRole.doctor)),
      );
      await expectLater(
        repo.getPatient(samplePatientKamlaId),
        throwsA(isA<UnauthorizedDataAccessException>()),
      );
    });

    test('patient cannot access another patient information', () async {
      final repo = SqlitePatientRepository(
        db,
        authFor(DataActor.patient(samplePatientMeeraId)),
      );
      await expectLater(
        repo.getPatient(samplePatientRaviId),
        throwsA(isA<UnauthorizedDataAccessException>()),
      );
    });

    test('unauthorized read is denied', () async {
      final settings = SqliteSettingsRepository(
        db,
        authFor(const DataActor.user(userId: sampleCaregiverId, role: UserRole.caregiver)),
      );
      await expectLater(
        settings.getSettings(samplePatientKamlaId),
        throwsA(isA<UnauthorizedDataAccessException>()),
      );
    });

    test('unauthorized write is denied', () async {
      final settings = SqliteSettingsRepository(
        db,
        authFor(const DataActor.user(userId: sampleDoctorId, role: UserRole.doctor)),
      );
      final existing = await SqliteSettingsRepository(
        db,
        authFor(const DataActor.user(userId: sampleCaregiverId, role: UserRole.caregiver)),
      ).getSettings(samplePatientMeeraId);
      await expectLater(
        settings.saveSettings(existing.copyWith(stillMode: true)),
        throwsA(isA<UnauthorizedDataAccessException>()),
      );
    });

    test('unauthorized delete is denied', () async {
      final family = SqliteFamilyRepository(
        db,
        authFor(const DataActor.user(userId: sampleCaregiverId, role: UserRole.caregiver)),
        const PhotoFileService(),
      );
      final members = await family.getFamilyMembers(samplePatientMeeraId);
      final unauthorized = SqliteFamilyRepository(
        db,
        authFor(const DataActor.user(userId: 'other_caregiver', role: UserRole.caregiver)),
        const PhotoFileService(),
      );
      await expectLater(
        unauthorized.deleteFamilyMember(samplePatientMeeraId, members.first.id),
        throwsA(isA<UnauthorizedDataAccessException>()),
      );
    });

    test('role switching does not leak previous session data', () async {
      final container = ProviderContainer(overrides: [
        appDatabaseProvider.overrideWithValue(db),
        dataAuthorizerProvider.overrideWith((ref) => DataAuthorizer(
              actorLookup: () {
                final session = ref.read(sessionControllerProvider);
                return switch (session.role) {
                  AppAccessRole.caregiver => const DataActor.user(userId: sampleCaregiverId, role: UserRole.caregiver),
                  AppAccessRole.doctor => const DataActor.user(userId: sampleDoctorId, role: UserRole.doctor),
                  AppAccessRole.patient => DataActor.patient(session.patientId ?? samplePatientMeeraId),
                  _ => null,
                };
              },
              canAccessAssignedPatient: (String patientId, DataActor a) async {
                if (a.role == null) return false;
                final row = await (db.select(db.patientAssignments)
                      ..where((t) => t.patientId.equals(patientId) & t.userId.equals(a.userId) & t.role.equals(a.role!.id)))
                    .getSingleOrNull();
                return row != null;
              },
            )),
      ]);
      addTearDown(container.dispose);

      container.read(sessionControllerProvider.notifier).signInCaregiver();
      final caregiverPatients = await container.read(patientRepositoryProvider).getPatientsForCaregiver(sampleCaregiverId);
      expect(caregiverPatients.map((p) => p.id), contains(samplePatientMeeraId));

      container.read(sessionControllerProvider.notifier).signOut();
      container.read(sessionControllerProvider.notifier).signInDoctor();
      await expectLater(
        container.read(patientRepositoryProvider).getPatient(samplePatientKamlaId),
        throwsA(isA<UnauthorizedDataAccessException>()),
      );
    });

    test('providers cannot bypass repository checks', () async {
      final container = ProviderContainer(overrides: [
        appDatabaseProvider.overrideWithValue(db),
      ]);
      addTearDown(container.dispose);
      // No active session.
      await expectLater(
        container.read(patientRepositoryProvider).getPatient(samplePatientMeeraId),
        throwsA(isA<UnauthorizedDataAccessException>()),
      );
    });

    test('direct repository calls cannot bypass authorization', () async {
      final sessionRepo = SqliteSessionRepository(
        db,
        authFor(const DataActor.user(userId: sampleCaregiverId, role: UserRole.caregiver)),
      );
      final session = GameSession(
        sessionId: 'unauth-session',
        patientId: samplePatientKamlaId,
        gameType: GameType.memoryRecall,
        startTime: DateTime(2026, 5, 20, 10),
        endTime: DateTime(2026, 5, 20, 10, 5),
        durationSeconds: 300,
        difficulty: Difficulty.easy,
        totalQuestions: 5,
        firstAttemptCorrect: 4,
        incorrectAttempts: 1,
        hintsUsed: 0,
        completionStatus: CompletionStatus.completed,
        syncStatus: SyncStatus.pending,
      );
      await expectLater(
        sessionRepo.saveSession(session),
        throwsA(isA<UnauthorizedDataAccessException>()),
      );

      final obsRepo = SqliteObservationRepository(
        db,
        authFor(const DataActor.user(userId: sampleDoctorId, role: UserRole.doctor)),
      );
      await expectLater(
        obsRepo.addObservation(Observation(
          id: 'obs-1',
          patientId: samplePatientMeeraId,
          authorUserId: sampleDoctorId,
          authorName: sampleDoctorName,
          authorRole: UserRole.doctor,
          text: 'note',
          createdAt: DateTime(2026, 5, 20),
        )),
        throwsA(isA<UnauthorizedDataAccessException>()),
      );

      final alertRepo = SqliteAlertRepository(
        db,
        authFor(const DataActor.user(userId: sampleDoctorId, role: UserRole.doctor)),
      );
      await expectLater(
        alertRepo.updateAlertState(
          patientId: samplePatientMeeraId,
          alertId: 'missing',
          state: AlertState.reviewed,
        ),
        throwsA(isA<UnauthorizedDataAccessException>()),
      );

      final familyRepo = SqliteFamilyRepository(
        db,
        authFor(const DataActor.user(userId: sampleCaregiverId, role: UserRole.caregiver)),
        const PhotoFileService(),
      );
      await expectLater(
        familyRepo.upsertFamilyMember(FamilyMember(
          id: 'f1',
          patientId: samplePatientKamlaId,
          name: 'X',
          relationship: Relationship.other,
          consent: PhotoConsent(
            recordedAt: DateTime(2026, 1, 1),
            recordedByName: 'n',
            patientOrGuardianConfirmed: true,
            personPicturedConfirmed: true,
          ),
          photoStoragePath: '/tmp/x.jpg',
        )),
        throwsA(isA<UnauthorizedDataAccessException>()),
      );
    });
  });
}
