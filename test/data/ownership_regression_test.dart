import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/local/sqlite_family_repository.dart';
import 'package:dementia_care/data/local/sqlite_session_repository.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late SampleData sample;
  late DataActor actor;
  late DataAuthorizer auth;

  setUp(() async {
    sample = SampleData.create(now: DateTime(2026, 5, 20, 12));
    database = AppDatabase(NativeDatabase.memory());
    await database.seedIfEmpty(sample);
    actor = const DataActor.user(
      userId: sampleCaregiverId,
      role: UserRole.caregiver,
    );
    auth = DataAuthorizer(
      actorLookup: () => actor,
      canAccessAssignedPatient: (String patientId, DataActor a) async =>
          a.role != null,
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('family member cannot be reassigned to another patient by ID', () async {
    final SqliteFamilyRepository repository = SqliteFamilyRepository(
      database,
      auth,
      const PhotoFileService(),
    );
    final String first = sample.patients.first.id;
    final String second = sample.patients.last.id;
    await repository.upsertFamilyMember(
      FamilyMember(
        id: 'shared-family-id',
        patientId: first,
        name: 'Anita',
        relationship: Relationship.mother,
      ),
    );
    expect(
      repository.upsertFamilyMember(
        FamilyMember(
          id: 'shared-family-id',
          patientId: second,
          name: 'Overwritten',
          relationship: Relationship.friend,
        ),
      ),
      throwsA(isA<ArgumentError>()),
    );
    final FamilyMember stored = await repository
        .getFamilyMember(first, 'shared-family-id')
        .then((FamilyMember? value) => value!);
    expect(stored.name, 'Anita');
  });

  test('session cannot be reassigned to another patient by ID', () async {
    final SqliteSessionRepository repository = SqliteSessionRepository(
      database,
      auth,
    );
    final String first = sample.patients.first.id;
    final String second = sample.patients.last.id;
    GameSession sessionFor(String patientId, int correct) => GameSession(
          sessionId: 'shared-session-id',
          patientId: patientId,
          gameType: GameType.memoryRecall,
          startTime: DateTime(2026, 5, 20, 10),
          durationSeconds: 60,
          difficulty: Difficulty.easy,
          totalQuestions: 5,
          firstAttemptCorrect: correct,
          incorrectAttempts: 5 - correct,
          hintsUsed: 0,
          completionStatus: CompletionStatus.completed,
        );
    await repository.saveSession(sessionFor(first, 3));
    expect(
      repository.saveSession(sessionFor(second, 5)),
      throwsA(isA<Exception>()),
    );
    final List<GameSession> stored =
        await repository.getSessionsForPatient(first);
    expect(
      stored
          .firstWhere((GameSession s) => s.sessionId == 'shared-session-id')
          .firstAttemptCorrect,
      3,
    );
  });
}
