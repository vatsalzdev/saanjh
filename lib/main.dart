import 'package:dementia_care/app.dart';
import 'package:dementia_care/core/l10n/locale_controller.dart';
import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/core/privacy/privacy_consent_service.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // English date data is built in, but initialising explicitly keeps the hook
  // in place for future locales.
  await initializeDateFormatting('en');

  final SharedPreferences preferences = await SharedPreferences.getInstance();

  // The local database is opened and seeded before the first frame so every
  // screen can read from it immediately. Demo content is only written once.
  final AppDatabase database = AppDatabase.open();
  final SampleData sampleData = SampleData.create();
  await database.seedIfEmpty(sampleData);

  final PrivacyConsentService privacyConsentService = PrivacyConsentService(
    preferences,
  );

  // Best-effort startup cleanup for orphaned managed family photos.
  // Runs only on app-owned files referenced by no family member row.
  try {
    final rows = await database.select(database.familyMemberRows).get();
    final referenced = <String>{
      for (final row in rows)
        if (row.photoStoragePath != null && row.photoStoragePath!.isNotEmpty)
          row.photoStoragePath!,
    };
    await const PhotoFileService().cleanupOrphanedPhotos(referenced);
  } catch (_) {
    // Never block app startup on cleanup.
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        privacyConsentServiceProvider.overrideWithValue(privacyConsentService),
        appDatabaseProvider.overrideWithValue(database),
        sampleDataProvider.overrideWithValue(sampleData),
      ],
      child: const SaanjhApp(),
    ),
  );
}
