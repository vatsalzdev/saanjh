import 'package:dementia_care/core/data_mode.dart';
import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/data/auth/authorization_provider.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/local/sqlite_alert_repository.dart';
import 'package:dementia_care/data/local/sqlite_family_repository.dart';
import 'package:dementia_care/data/local/sqlite_patient_repository.dart';
import 'package:dementia_care/data/local/sqlite_profile_repository.dart';
import 'package:dementia_care/data/local/sqlite_reminiscence_repository.dart';
import 'package:dementia_care/data/local/sqlite_session_repository.dart';
import 'package:dementia_care/data/local/sqlite_settings_repository.dart';
import 'package:dementia_care/data/repositories/alert_repository.dart';
import 'package:dementia_care/data/repositories/family_repository.dart';
import 'package:dementia_care/data/repositories/patient_repository.dart';
import 'package:dementia_care/data/repositories/profile_repository.dart';
import 'package:dementia_care/data/repositories/reminiscence_repository.dart';
import 'package:dementia_care/data/repositories/session_repository.dart';
import 'package:dementia_care/data/repositories/settings_repository.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Overridden in `main()` after the database is opened and seeded, and in
/// tests with an in-memory database.
final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>(
  (Ref ref) => throw UnimplementedError(
    'appDatabaseProvider must be overridden in main() or in a test.',
  ),
);

/// Sample data is built once per app scope. The database is seeded from this
/// on first launch in demo mode.
final Provider<SampleData> sampleDataProvider = Provider<SampleData>(
  (Ref ref) => SampleData.create(),
);

final Provider<DataMode> dataModeProvider = Provider<DataMode>(
  (Ref ref) => DataMode.sample,
);

final Provider<PhotoFileService> photoFileServiceProvider =
    Provider<PhotoFileService>((Ref ref) => const PhotoFileService());

final Provider<ProfileRepository> profileRepositoryProvider =
    Provider<ProfileRepository>(
      (Ref ref) => SqliteProfileRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(photoFileServiceProvider),
      ),
    );

final Provider<PatientRepository> patientRepositoryProvider =
    Provider<PatientRepository>(
      (Ref ref) => SqlitePatientRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(dataAuthorizerProvider),
      ),
    );

final Provider<FamilyRepository> familyRepositoryProvider =
    Provider<FamilyRepository>(
      (Ref ref) => SqliteFamilyRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(dataAuthorizerProvider),
        ref.watch(photoFileServiceProvider),
      ),
    );

final Provider<ReminiscenceRepository> reminiscenceRepositoryProvider =
    Provider<ReminiscenceRepository>(
      (Ref ref) => SqliteReminiscenceRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(dataAuthorizerProvider),
        ref.watch(photoFileServiceProvider),
      ),
    );

final Provider<SessionRepository> sessionRepositoryProvider =
    Provider<SessionRepository>(
      (Ref ref) => SqliteSessionRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(dataAuthorizerProvider),
      ),
    );

final Provider<SettingsRepository> settingsRepositoryProvider =
    Provider<SettingsRepository>(
      (Ref ref) => SqliteSettingsRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(dataAuthorizerProvider),
      ),
    );

final Provider<AlertRepository> alertRepositoryProvider =
    Provider<AlertRepository>(
      (Ref ref) => SqliteAlertRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(dataAuthorizerProvider),
      ),
    );
