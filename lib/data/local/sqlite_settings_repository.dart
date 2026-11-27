import 'dart:convert';

import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/repositories/settings_repository.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';

class SqliteSettingsRepository implements SettingsRepository {
  SqliteSettingsRepository(this._db, this._auth);

  final AppDatabase _db;
  final DataAuthorizer _auth;

  @override
  Future<CareSettings> getSettings(String patientId) async {
    await _auth.requirePatientAccess(patientId);
    final CareSettingsRow? row =
        await (_db.select(_db.careSettingsRows)..where(
              (CareSettingsRows table) => table.patientId.equals(patientId),
            ))
            .getSingleOrNull();
    if (row == null) {
      return _defaultsFor(patientId);
    }
    final Object? decoded = jsonDecode(row.settingsJson);
    if (decoded is Map<String, Object?>) {
      return CareSettings.fromJson(decoded);
    }
    return _defaultsFor(patientId);
  }

  @override
  Future<void> saveSettings(CareSettings settings) async {
    await _auth.requireCaregiverWrite(settings.patientId);
    await _db
        .into(_db.careSettingsRows)
        .insertOnConflictUpdate(
          CareSettingsRowsCompanion.insert(
            patientId: settings.patientId,
            settingsJson: jsonEncode(settings.toJson()),
          ),
        );
  }

  CareSettings _defaultsFor(String patientId) {
    return CareSettings(
      patientId: patientId,
      games: <GameType, GameSettings>{
        for (final GameType gameType in GameType.values)
          gameType: GameSettings(
            gameType: gameType,
            difficulty: Difficulty.easy,
            questionsPerSession: gameType == GameType.whereDoesItBelong ? 8 : 5,
          ),
      },
    );
  }
}
