import 'dart:convert';
import 'dart:io';

import 'package:dementia_care/data/models/alert_record.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/models/observation.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/data/models/photo_consent.dart';
import 'package:dementia_care/data/models/reminiscence_image.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/data/models/user_gender.dart';
import 'package:dementia_care/data/models/user_profile.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/sync_status.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class ProfileRows extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get age => integer()();
  TextColumn get gender => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class PatientRows extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get dateOfBirth => dateTime()();
  TextColumn get avatarAssetPath => text().nullable()();
  TextColumn get primaryCaregiverName => text().nullable()();
  TextColumn get primaryDoctorName => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class PatientAssignments extends Table {
  TextColumn get patientId => text()();
  TextColumn get userId => text()();
  TextColumn get role => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{patientId, userId};
}

class FamilyMemberRows extends Table {
  TextColumn get id => text()();
  TextColumn get patientId => text()();
  TextColumn get name => text()();
  TextColumn get relationship => text()();
  TextColumn get photoAssetPath => text().nullable()();
  TextColumn get photoStoragePath => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get consentJson => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class ReminiscenceRows extends Table {
  TextColumn get id => text()();
  TextColumn get patientId => text()();
  TextColumn get imagePath => text()();
  TextColumn get caption => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class GameSessionRows extends Table {
  TextColumn get sessionId => text()();
  TextColumn get patientId => text()();
  TextColumn get gameType => text()();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime().nullable()();
  IntColumn get durationSeconds => integer()();
  TextColumn get difficulty => text()();
  IntColumn get totalQuestions => integer()();
  IntColumn get firstAttemptCorrect => integer()();
  IntColumn get incorrectAttempts => integer()();
  IntColumn get hintsUsed => integer()();
  TextColumn get completionStatus => text()();
  TextColumn get syncStatus => text()();
  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{sessionId};
}

class CareSettingsRows extends Table {
  TextColumn get patientId => text()();
  TextColumn get settingsJson => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{patientId};
}

class ObservationRows extends Table {
  TextColumn get id => text()();
  TextColumn get patientId => text()();
  TextColumn get authorUserId => text()();
  TextColumn get authorName => text()();
  TextColumn get authorRole => text()();
  TextColumn get body => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class AlertRows extends Table {
  TextColumn get id => text()();
  TextColumn get patientId => text()();
  TextColumn get type => text()();
  TextColumn get state => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get reviewedAt => dateTime().nullable()();
  TextColumn get reviewedBy => text().nullable()();
  TextColumn get supportingDataJson => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DriftDatabase(
  tables: <Type>[
    ProfileRows,
    PatientRows,
    PatientAssignments,
    FamilyMemberRows,
    ReminiscenceRows,
    GameSessionRows,
    CareSettingsRows,
    ObservationRows,
    AlertRows,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database. Call from a background isolate at startup.
  factory AppDatabase.open() {
    return AppDatabase(_openConnection());
  }

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator migrator) async {
      await migrator.createAll();
      await _createCascadeTriggers();
    },
    // Keep each step additive and idempotent; never recreate v1 tables or drop
    // columns without a tested copy-table step.
    onUpgrade: (Migrator migrator, int from, int to) async {
      if (from < 2 && to >= 2) {
        // No v2 fields yet: nothing to run.
      }
      if (from < 3 && to >= 3) {
        await migrator.createTable(profileRows);
        await _createCascadeTriggers();
      }
      if (from < 4 && to >= 4) {
        await migrator.createTable(reminiscenceRows);
        await customStatement('DROP TRIGGER IF EXISTS profile_cascade_delete');
        await _createCascadeTriggers();
      }
    },
    // Downgrades are not supported by the shipped app; leave data untouched
    // rather than deleting a user's care history.
  );

  /// SQLite triggers make profile deletion remove every owned row even if a
  /// future caller forgets to clean up a child table.
  Future<void> _createCascadeTriggers() async {
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS profile_cascade_delete
      AFTER DELETE ON profile_rows
      BEGIN
        DELETE FROM game_session_rows WHERE patient_id = OLD.id;
        DELETE FROM family_member_rows WHERE patient_id = OLD.id;
        DELETE FROM care_settings_rows WHERE patient_id = OLD.id;
        DELETE FROM observation_rows WHERE patient_id = OLD.id;
        DELETE FROM alert_rows WHERE patient_id = OLD.id;
        DELETE FROM reminiscence_rows WHERE patient_id = OLD.id;
        DELETE FROM patient_assignments WHERE patient_id = OLD.id;
        DELETE FROM patient_rows WHERE id = OLD.id;
      END;
    ''');
  }

  /// Inserts the demo content once. Real users start with an empty database in
  /// live mode; sample mode seeds deliberately so every screen has content.
  Future<void> seedIfEmpty(SampleData sample) async {
    final int patientCount = await patientRows.count().getSingle();
    if (patientCount > 0) {
      return;
    }
    await batch((Batch batch) {
      batch.insertAll(patientRows, <PatientRowsCompanion>[
        for (final Patient patient in sample.patients)
          PatientRowsCompanion.insert(
            id: patient.id,
            name: patient.name,
            dateOfBirth: patient.dateOfBirth,
            avatarAssetPath: Value<String?>(patient.avatarAssetPath),
            primaryCaregiverName: Value<String?>(
              patient.primaryCaregiverName,
            ),
            primaryDoctorName: Value<String?>(patient.primaryDoctorName),
          ),
      ]);
      for (final MapEntry<String, List<String>> entry
          in sample.caregiverAssignments.entries) {
        for (final String patientId in entry.value) {
          batch.insert(
            patientAssignments,
            PatientAssignmentsCompanion.insert(
              patientId: patientId,
              userId: entry.key,
              role: UserRole.caregiver.id,
            ),
          );
        }
      }
      for (final MapEntry<String, List<String>> entry
          in sample.doctorAssignments.entries) {
        for (final String patientId in entry.value) {
          batch.insert(
            patientAssignments,
            PatientAssignmentsCompanion.insert(
              patientId: patientId,
              userId: entry.key,
              role: UserRole.doctor.id,
            ),
          );
        }
      }
      for (final List<FamilyMember> members
          in sample.familyMembersByPatient.values) {
        batch.insertAll(familyMemberRows, <FamilyMemberRowsCompanion>[
          for (final FamilyMember member in members)
            FamilyMemberRowsCompanion.insert(
              id: member.id,
              patientId: member.patientId,
              name: member.name,
              relationship: member.relationship.id,
              photoAssetPath: Value<String?>(member.photoAssetPath),
              photoStoragePath: Value<String?>(member.photoStoragePath),
              isActive: Value<bool>(member.isActive),
              consentJson: Value<String?>(
                member.consent == null
                    ? null
                    : jsonEncode(member.consent!.toJson()),
              ),
            ),
        ]);
      }
      batch.insertAll(gameSessionRows, <GameSessionRowsCompanion>[
        for (final GameSession session in sample.sessions)
          GameSessionRowsCompanion.insert(
            sessionId: session.sessionId,
            patientId: session.patientId,
            gameType: session.gameType.id,
            startTime: session.startTime,
            endTime: Value<DateTime?>(session.endTime),
            durationSeconds: session.durationSeconds,
            difficulty: session.difficulty.id,
            totalQuestions: session.totalQuestions,
            firstAttemptCorrect: session.firstAttemptCorrect,
            incorrectAttempts: session.incorrectAttempts,
            hintsUsed: session.hintsUsed,
            completionStatus: session.completionStatus.id,
            syncStatus: session.syncStatus.id,
            schemaVersion: Value<int>(session.schemaVersion),
          ),
      ]);
      for (final MapEntry<String, CareSettings> entry
          in sample.settingsByPatient.entries) {
        batch.insert(
          careSettingsRows,
          CareSettingsRowsCompanion.insert(
            patientId: entry.key,
            settingsJson: jsonEncode(entry.value.toJson()),
          ),
        );
      }
      batch.insertAll(observationRows, <ObservationRowsCompanion>[
        for (final Observation observation in sample.observations)
          ObservationRowsCompanion.insert(
            id: observation.id,
            patientId: observation.patientId,
            authorUserId: observation.authorUserId,
            authorName: observation.authorName,
            authorRole: observation.authorRole.id,
            body: observation.text,
            createdAt: observation.createdAt,
          ),
      ]);
      batch.insertAll(alertRows, <AlertRowsCompanion>[
        for (final AlertRecord alert in sample.alerts)
          AlertRowsCompanion.insert(
            id: alert.id,
            patientId: alert.patientId,
            type: alert.type.id,
            state: alert.state.id,
            createdAt: alert.createdAt,
            reviewedAt: Value<DateTime?>(alert.reviewedAt),
            reviewedBy: Value<String?>(alert.reviewedBy),
            supportingDataJson: jsonEncode(alert.supportingData),
          ),
      ]);
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final Directory dir = await getApplicationDocumentsDirectory();
    final File file = File(p.join(dir.path, 'saanjh_care.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

/// Helpers used by repositories to keep mapping in one place.
extension ProfileRowMapper on ProfileRow {
  UserProfile toModel() => UserProfile(
    id: id,
    name: name,
    age: age,
    gender: UserGender.fromId(gender),
    createdAt: createdAt,
  );
}

extension PatientRowMapper on PatientRow {
  Patient toModel() => Patient(
    id: id,
    name: name,
    dateOfBirth: dateOfBirth,
    avatarAssetPath: avatarAssetPath,
    primaryCaregiverName: primaryCaregiverName,
    primaryDoctorName: primaryDoctorName,
  );
}

extension FamilyMemberRowMapper on FamilyMemberRow {
  FamilyMember toModel() {
    final Object? consent = consentJson == null
        ? null
        : jsonDecode(consentJson!);
    return FamilyMember(
      id: id,
      patientId: patientId,
      name: name,
      relationship: Relationship.fromId(relationship),
      photoAssetPath: photoAssetPath,
      photoStoragePath: photoStoragePath,
      isActive: isActive,
      consent: consent is Map<String, Object?>
          ? PhotoConsent.fromJson(consent)
          : null,
    );
  }
}

extension ReminiscenceRowMapper on ReminiscenceRow {
  ReminiscenceImage toModel() => ReminiscenceImage(
    id: id,
    patientId: patientId,
    imagePath: imagePath,
    caption: caption,
  );
}

extension GameSessionRowMapper on GameSessionRow {
  GameSession toModel() => GameSession(
    sessionId: sessionId,
    patientId: patientId,
    gameType: GameType.fromId(gameType),
    startTime: startTime,
    endTime: endTime,
    durationSeconds: durationSeconds,
    difficulty: Difficulty.fromId(difficulty),
    totalQuestions: totalQuestions,
    firstAttemptCorrect: firstAttemptCorrect,
    incorrectAttempts: incorrectAttempts,
    hintsUsed: hintsUsed,
    completionStatus: CompletionStatus.fromId(completionStatus),
    syncStatus: SyncStatus.fromId(syncStatus),
    schemaVersion: schemaVersion,
  );
}

extension ObservationRowMapper on ObservationRow {
  Observation toModel() => Observation(
    id: id,
    patientId: patientId,
    authorUserId: authorUserId,
    authorName: authorName,
    authorRole: UserRole.fromId(authorRole),
    text: body,
    createdAt: createdAt,
  );
}

extension AlertRowMapper on AlertRow {
  AlertRecord toModel() {
    final Object? data = jsonDecode(supportingDataJson);
    return AlertRecord(
      id: id,
      patientId: patientId,
      type: AlertType.fromId(type),
      state: AlertState.fromId(state),
      createdAt: createdAt,
      reviewedAt: reviewedAt,
      reviewedBy: reviewedBy,
      supportingData: data is Map<String, Object?>
          ? <String, num>{
              for (final MapEntry<String, Object?> entry in data.entries)
                if (entry.value is num) entry.key: entry.value! as num,
            }
          : const <String, num>{},
    );
  }
}