import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/data/models/user_profile.dart';
import 'package:dementia_care/data/repositories/profile_repository.dart';

class SqliteProfileRepository implements ProfileRepository {
  SqliteProfileRepository(this._db, this._files);

  final AppDatabase _db;
  final PhotoFileService _files;

  @override
  Future<UserProfile?> getProfile() async {
    final ProfileRow? row = await (_db.select(
      _db.profileRows,
    )..limit(1)).getSingleOrNull();
    return row?.toModel();
  }

  @override
  Stream<UserProfile?> watchProfile() {
    return (_db.select(_db.profileRows)..limit(1)).watch().map(
      (List<ProfileRow> rows) => rows.isEmpty ? null : rows.first.toModel(),
    );
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    // The profile id is also the patient id, so every existing patient-scoped
    // table (sessions, family, settings) works without a second mapping.
    await _db.transaction(() async {
      await _db
          .into(_db.profileRows)
          .insertOnConflictUpdate(
            ProfileRowsCompanion.insert(
              id: profile.id,
              name: profile.name,
              age: profile.age,
              gender: profile.gender.id,
              createdAt: profile.createdAt,
            ),
          );
      final Patient? existing = await _patient(profile.id);
      await _db
          .into(_db.patientRows)
          .insertOnConflictUpdate(
            PatientRowsCompanion.insert(
              id: profile.id,
              name: profile.name,
              dateOfBirth:
                  existing?.dateOfBirth ?? _birthDate(profile),
            ),
          );
    });
  }

  @override
  Future<void> deleteProfile(String profileId) async {
    final List<FamilyMemberRow> familyRows =
        await (_db.select(_db.familyMemberRows)
              ..where(
                (FamilyMemberRows table) => table.patientId.equals(profileId),
              ))
            .get();
    final List<ReminiscenceRow> reminiscenceRows =
        await (_db.select(_db.reminiscenceRows)
              ..where(
                (ReminiscenceRows table) => table.patientId.equals(profileId),
              ))
            .get();
    // A SQLite trigger removes sessions, family, settings, observations,
    // alerts, memories, assignments and the patient row in the same statement.
    await (_db.delete(
      _db.profileRows,
    )..where((ProfileRows table) => table.id.equals(profileId))).go();
    for (final FamilyMemberRow row in familyRows) {
      await _files.deleteManagedPhoto(row.photoStoragePath);
    }
    for (final ReminiscenceRow row in reminiscenceRows) {
      await _files.deleteManagedPhoto(row.imagePath);
    }
  }

  Future<Patient?> _patient(String patientId) async {
    final PatientRow? row =
        await (_db.select(_db.patientRows)
              ..where((PatientRows table) => table.id.equals(patientId)))
            .getSingleOrNull();
    return row?.toModel();
  }

  DateTime _birthDate(UserProfile profile) {
    final DateTime now = profile.createdAt;
    return DateTime(now.year - profile.age, now.month, now.day);
  }
}
