import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/repositories/settings_repository.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';

class SampleSettingsRepository implements SettingsRepository {
  SampleSettingsRepository(SampleData data, this._auth)
    : _settings = Map<String, CareSettings>.of(data.settingsByPatient);

  final Map<String, CareSettings> _settings;
  final DataAuthorizer _auth;

  @override
  Future<CareSettings> getSettings(String patientId) async {
    await _auth.requirePatientAccess(patientId);
    return _settings[patientId] ?? _defaultsFor(patientId);
  }

  @override
  Future<void> saveSettings(CareSettings settings) async {
    await _auth.requireCaregiverWrite(settings.patientId);
    _settings[settings.patientId] = settings;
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
