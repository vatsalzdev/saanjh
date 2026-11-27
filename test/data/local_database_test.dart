import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/local/sqlite_alert_repository.dart';
import 'package:dementia_care/data/local/sqlite_family_repository.dart';
import 'package:dementia_care/data/local/sqlite_observation_repository.dart';
import 'package:dementia_care/data/local/sqlite_patient_repository.dart';
import 'package:dementia_care/data/local/sqlite_session_repository.dart';
import 'package:dementia_care/data/local/sqlite_settings_repository.dart';
import 'package:dementia_care/data/models/alert_record.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/models/observation.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/data/models/photo_consent.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/sync_status.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late SampleData sample;
  late DataAuthorizer caregiverAuth;
  late DataAuthorizer doctorAuth;

  DataAuthorizer authFor(DataActor actor) => DataAuthorizer(
        actorLookup: () => actor,
        canAccessAssignedPatient: (String patientId, DataActor a) async {
          if (a.role == null) return false;
          final row = await (database.select(database.patientAssignments)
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
    database = AppDatabase(NativeDatabase.memory());
    await database.seedIfEmpty(sample);
    caregiverAuth = authFor(const DataActor.user(userId: sampleCaregiverId, role: UserRole.caregiver));
    doctorAuth = authFor(const DataActor.user(userId: sampleDoctorId, role: UserRole.doctor));
  });

  tearDown(() async {
    await database.close();
  });

  test('seeds once and never duplicates on a second seed', () async {
    await database.seedIfEmpty(sample);
    final SqlitePatientRepository caregiverRepo = SqlitePatientRepository(database, caregiverAuth);
    final SqlitePatientRepository doctorRepo = SqlitePatientRepository(database, doctorAuth);
    expect(await caregiverRepo.getPatientsForCaregiver(sampleCaregiverId), hasLength(2));
    expect(await doctorRepo.getPatientsForDoctor(sampleDoctorId), hasLength(2));
  });

  test('assignment-scoped patient reads', () async {
    final SqlitePatientRepository caregiverRepo = SqlitePatientRepository(database, caregiverAuth);
    final SqlitePatientRepository doctorRepo = SqlitePatientRepository(database, doctorAuth);
    final List<Patient> caregiverPatients = await caregiverRepo
        .getPatientsForCaregiver(sampleCaregiverId);
    expect(
      caregiverPatients.map((Patient p) => p.id),
      isNot(contains(samplePatientKamlaId)),
    );
    await expectLater(
      caregiverRepo.getPatient(samplePatientKamlaId),
      throwsA(isA<UnauthorizedDataAccessException>()),
    );
    await expectLater(
      doctorRepo.getPatient(samplePatientKamlaId),
      throwsA(isA<UnauthorizedDataAccessException>()),
    );
  });

  test('settings persist per patient and fall back to safe defaults', () async {
    final SqliteSettingsRepository repository = SqliteSettingsRepository(database, caregiverAuth);
    final CareSettings original = await repository.getSettings(
      samplePatientMeeraId,
    );
    await repository.saveSettings(
      original.copyWith(
        stillMode: true,
        observationSeconds: 12,
        targetSessionsPerWeek: 6,
        games: <GameType, GameSettings>{
          ...original.games,
          GameType.memoryRecall: const GameSettings(
            gameType: GameType.memoryRecall,
            difficulty: Difficulty.advanced,
            questionsPerSession: 7,
          ),
        },
      ),
    );
    final CareSettings reloaded = await repository.getSettings(
      samplePatientMeeraId,
    );
    expect(reloaded.stillMode, isTrue);
    expect(reloaded.observationSeconds, 12);
    expect(reloaded.targetSessionsPerWeek, 6);
    expect(
      reloaded.settingsFor(GameType.memoryRecall).difficulty,
      Difficulty.advanced,
    );
    expect(
      reloaded.settingsFor(GameType.memoryRecall).questionsPerSession,
      7,
    );

    await expectLater(
      repository.getSettings('unknown'),
      throwsA(isA<UnauthorizedDataAccessException>()),
    );
  });

  test('sessions save, filter by date and move through sync states', () async {
    final SqliteSessionRepository repository = SqliteSessionRepository(database, caregiverAuth);
    final GameSession added = GameSession(
      sessionId: 'new-session',
      patientId: samplePatientMeeraId,
      gameType: GameType.whoIsThis,
      startTime: DateTime(2026, 5, 20, 12),
      endTime: DateTime(2026, 5, 20, 12, 4),
      durationSeconds: 240,
      difficulty: Difficulty.easy,
      totalQuestions: 5,
      firstAttemptCorrect: 4,
      incorrectAttempts: 1,
      hintsUsed: 0,
      completionStatus: CompletionStatus.completed,
    );
    await repository.saveSession(added);

    final List<GameSession> recent = await repository.getSessionsForPatient(
      samplePatientMeeraId,
      from: DateTime(2026, 5, 20, 11),
      to: DateTime(2026, 5, 20, 12, 30),
    );
    expect(recent, hasLength(1));
    expect(recent.first.sessionId, 'new-session');

    final List<GameSession> pending = await repository.getPendingSessions();
    expect(pending.map((GameSession s) => s.sessionId), contains('new-session'));

    await repository.markSynced('new-session');
    final List<GameSession> after = await repository.getSessionsForPatient(
      samplePatientMeeraId,
    );
    expect(
      after.firstWhere((GameSession s) => s.sessionId == 'new-session').syncStatus,
      SyncStatus.synced,
    );
  });

  test('family members can be added, updated and deleted', () async {
    final SqliteFamilyRepository repository = SqliteFamilyRepository(database, caregiverAuth, const PhotoFileService());
    final int before = (await repository.getFamilyMembers(
      samplePatientMeeraId,
    )).length;
    final FamilyMember added = FamilyMember(
      id: 'new-family',
      patientId: samplePatientMeeraId,
      name: 'Test Person',
      relationship: Relationship.friend,
      consent: PhotoConsent(
        recordedAt: DateTime(2026, 5, 20),
        recordedByName: 'Anita Sharma',
        patientOrGuardianConfirmed: true,
        personPicturedConfirmed: true,
      ),
    );
    await repository.upsertFamilyMember(added);
    expect(
      await repository.getFamilyMembers(samplePatientMeeraId),
      hasLength(before + 1),
    );
    await repository.upsertFamilyMember(added.copyWith(name: 'Renamed'));
    final List<FamilyMember> members = await repository.getFamilyMembers(
      samplePatientMeeraId,
    );
    expect(
      members.firstWhere((FamilyMember m) => m.id == 'new-family').name,
      'Renamed',
    );
    await repository.deleteFamilyMember(samplePatientMeeraId, 'new-family');
    expect(
      await repository.getFamilyMembers(samplePatientMeeraId),
      hasLength(before),
    );
  });

  test('care notes and alerts persist', () async {
    final SqliteObservationRepository notes = SqliteObservationRepository(database, caregiverAuth);
    final int before = (await notes.getObservations(
      samplePatientMeeraId,
    )).length;
    await notes.addObservation(
      Observation(
        id: 'new-note',
        patientId: samplePatientMeeraId,
        authorUserId: sampleCaregiverId,
        authorName: sampleCaregiverName,
        authorRole: UserRole.caregiver,
        text: 'A calm afternoon.',
        createdAt: DateTime(2026, 5, 20, 15),
      ),
    );
    final List<Observation> observations = await notes.getObservations(
      samplePatientMeeraId,
    );
    expect(observations, hasLength(before + 1));
    expect(observations.first.id, 'new-note');

    final SqliteAlertRepository alerts = SqliteAlertRepository(database, caregiverAuth);
    final List<AlertRecord> initial = await alerts.getAlerts(
      samplePatientMeeraId,
    );
    expect(initial, isNotEmpty);
    await alerts.updateAlertState(
      patientId: samplePatientMeeraId,
      alertId: initial.first.id,
      state: AlertState.reviewed,
      reviewedAt: DateTime(2026, 5, 20),
      reviewedBy: sampleCaregiverName,
    );
    final List<AlertRecord> updated = await alerts.getAlerts(
      samplePatientMeeraId,
    );
    expect(updated.first.state, AlertState.reviewed);
  });
}
