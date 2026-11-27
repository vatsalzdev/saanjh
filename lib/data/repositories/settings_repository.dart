import 'package:dementia_care/data/models/care_settings.dart';

abstract interface class SettingsRepository {
  Future<CareSettings> getSettings(String patientId);

  Future<void> saveSettings(CareSettings settings);
}
