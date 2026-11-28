import 'package:dementia_care/app.dart';
import 'package:dementia_care/core/auth/app_session.dart';
import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/core/l10n/locale_controller.dart';
import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/core/privacy/privacy_consent_service.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/local/sqlite_profile_repository.dart';
import 'package:dementia_care/data/models/user_profile.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Both families ship in assets/fonts; never reach out to Google at runtime.
  GoogleFonts.config.allowRuntimeFetching = false;

  // English date data is built in, but initialising explicitly keeps the hook
  // in place for future locales.
  await initializeDateFormatting('en');

  final SharedPreferences preferences = await SharedPreferences.getInstance();

  // The local database is opened before the first frame. A missing profile
  // sends the router to onboarding; no demo patients are seeded.
  final AppDatabase database = AppDatabase.open();
  final UserProfile? profile = await SqliteProfileRepository(
    database,
    const PhotoFileService(),
  ).getProfile();

  final PrivacyConsentService privacyConsentService = PrivacyConsentService(
    preferences,
  );

  // Best-effort startup cleanup for orphaned managed photos.
  // Runs only on app-owned files referenced by no family or memory row.
  try {
    final rows = await database.select(database.familyMemberRows).get();
    final memories = await database.select(database.reminiscenceRows).get();
    final referenced = <String>{
      for (final row in rows)
        if (row.photoStoragePath != null && row.photoStoragePath!.isNotEmpty)
          row.photoStoragePath!,
      for (final row in memories)
        if (row.imagePath.isNotEmpty) row.imagePath,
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
        sessionControllerProvider.overrideWith(
          () => _StartupSessionController(profile?.id),
        ),
      ],
      child: const SaanjhApp(),
    ),
  );
}

class _StartupSessionController extends SessionController {
  _StartupSessionController(this._patientId);

  final String? _patientId;

  @override
  AppSession build() => AppSession(patientId: _patientId);
}
