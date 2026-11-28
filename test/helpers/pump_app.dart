import 'package:dementia_care/app.dart';
import 'package:dementia_care/core/audio/music_player.dart';
import 'package:dementia_care/core/auth/app_session.dart';
import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/core/audio/speech_service.dart';
import 'package:dementia_care/core/l10n/locale_controller.dart';
import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/core/privacy/privacy_consent_service.dart';
import 'package:dementia_care/core/media/photo_picker.dart';
import 'package:dementia_care/core/security/pin_service.dart';
import 'package:dementia_care/data/auth/authorization_provider.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/data/models/user_gender.dart';
import 'package:dementia_care/data/models/user_profile.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/data/repositories/alert_repository.dart';
import 'package:dementia_care/data/repositories/family_repository.dart';
import 'package:dementia_care/data/repositories/reminiscence_repository.dart';
import 'package:dementia_care/data/repositories/session_repository.dart';
import 'package:dementia_care/data/sample/sample_alert_repository.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/data/sample/sample_family_repository.dart';
import 'package:dementia_care/data/sample/sample_patient_repository.dart';
import 'package:dementia_care/data/sample/sample_profile_repository.dart';
import 'package:dementia_care/data/sample/sample_reminiscence_repository.dart';
import 'package:dementia_care/data/sample/sample_session_repository.dart';
import 'package:dementia_care/data/sample/sample_settings_repository.dart';
import 'package:dementia_care/features/caregiver_ai/application/chat_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pumps the real app against an in-memory database and platform-free audio.
Future<void> pumpSaanjhApp(
  WidgetTester tester, {
  Size size = const Size(412, 915),
  double devicePixelRatio = 3,
  double textScale = 1,
  bool pinConfigured = false,
  bool privacyAcknowledged = true,
  InMemoryPinService? pinServiceOverride,
  SampleData? sampleOverride,
  SessionRepository? sessionRepositoryOverride,
  MusicService? musicServiceOverride,
  SpeechService? speechServiceOverride,
  PhotoPickerService? photoPickerServiceOverride,
  PhotoFileService? photoFileServiceOverride,
  ChatService? chatServiceOverride,
  AlertRepository Function(Ref ref)? alertRepositoryBuilder,
  FamilyRepository Function(Ref ref)? familyRepositoryBuilder,
  ReminiscenceRepository Function(Ref ref)? reminiscenceRepositoryBuilder,
  AppSession? initialSession,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    if (privacyAcknowledged)
      PrivacyConsentService.privacyNoticeAcknowledgedKey: true,
  });
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  final PrivacyConsentService privacyConsentService = PrivacyConsentService(
    preferences,
  );

  final SampleData sample = sampleOverride ?? SampleData.create();
  final Patient meera = sample.patientById(samplePatientMeeraId)!;
  final UserProfile sampleProfile = UserProfile(
    id: meera.id,
    name: meera.name,
    age: 79,
    gender: UserGender.female,
    createdAt: DateTime(2026),
  );

  final InMemoryPinService pinService =
      pinServiceOverride ?? InMemoryPinService();
  if (pinConfigured) {
    await pinService.setPin('1234');
  }

  tester.view.physicalSize = size * devicePixelRatio;
  tester.view.devicePixelRatio = devicePixelRatio;
  addTearDown(tester.view.reset);

  if (textScale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        privacyConsentServiceProvider.overrideWithValue(privacyConsentService),
        privacyNoticeAcknowledgedProvider.overrideWith(
          (ref) => privacyAcknowledged,
        ),
        sampleDataProvider.overrideWithValue(sample),
        dataAuthorizerProvider.overrideWith(
          (Ref ref) => ref.watch(sampleDataAuthorizerProvider),
        ),
        patientRepositoryProvider.overrideWith(
          (Ref ref) => SamplePatientRepository(
            sample,
            ref.watch(sampleDataAuthorizerProvider),
          ),
        ),
        profileRepositoryProvider.overrideWith(
          (Ref ref) => SampleProfileRepository(sample, sampleProfile),
        ),
        familyRepositoryProvider.overrideWith(
          (Ref ref) =>
              familyRepositoryBuilder?.call(ref) ??
              SampleFamilyRepository(
                sample,
                ref.watch(sampleDataAuthorizerProvider),
                const PhotoFileService(),
              ),
        ),
        sessionRepositoryProvider.overrideWith(
          (Ref ref) =>
              sessionRepositoryOverride ??
              SampleSessionRepository(
                sample,
                ref.watch(sampleDataAuthorizerProvider),
              ),
        ),
        reminiscenceRepositoryProvider.overrideWith(
          (Ref ref) =>
              reminiscenceRepositoryBuilder?.call(ref) ??
              SampleReminiscenceRepository(
                sample,
                ref.watch(sampleDataAuthorizerProvider),
                photoFileServiceOverride ?? const PhotoFileService(),
              ),
        ),
        settingsRepositoryProvider.overrideWith(
          (Ref ref) => SampleSettingsRepository(
            sample,
            ref.watch(sampleDataAuthorizerProvider),
          ),
        ),
        alertRepositoryProvider.overrideWith(
          (Ref ref) =>
              alertRepositoryBuilder?.call(ref) ??
              SampleAlertRepository(
                sample,
                ref.watch(sampleDataAuthorizerProvider),
              ),
        ),
        photoFileServiceProvider.overrideWithValue(
          photoFileServiceOverride ?? const PhotoFileService(),
        ),
        pinServiceProvider.overrideWithValue(pinService),
        photoPickerServiceProvider.overrideWithValue(
          photoPickerServiceOverride ?? _FakePhotoPickerService(),
        ),
        chatServiceProvider.overrideWithValue(
          chatServiceOverride ?? const MockChatService(),
        ),
        musicServiceProvider.overrideWithValue(
          musicServiceOverride ?? _FakeMusicService(),
        ),
        speechServiceProvider.overrideWithValue(
          speechServiceOverride ?? _FakeSpeechService(),
        ),
        sessionControllerProvider.overrideWith(
          () => _FixedSessionController(
            initialSession ?? const AppSession(patientId: samplePatientMeeraId),
          ),
        ),
      ],
      child: const SaanjhApp(),
    ),
  );
  await tester.pumpAndSettle();
  await GoogleFonts.pendingFonts();
  await tester.pumpAndSettle();
}

/// Games live on their own Daybreak screen; tests enter them through the nav.
Future<void> openGame(WidgetTester tester, String gameId) async {
  final Finder nav = find.byKey(const Key('nav-games'));
  await tester.ensureVisible(nav);
  await tester.tap(nav);
  await tester.pumpAndSettle();

  final Finder tile = find.byKey(Key('game-card-$gameId'));
  await tester.ensureVisible(tile);
  await tester.tap(tile);
  await tester.pumpAndSettle();
}

class _FakeMusicService implements MusicService {
  @override
  Future<void> dispose() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> play(String assetPath) async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> stop() async {}
}

class _FakeSpeechService implements SpeechService {
  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stop() async {}
}

class _FakePhotoPickerService implements PhotoPickerService {
  @override
  Future<String?> pickAndStore() async => null;
}

class _FixedSessionController extends SessionController {
  _FixedSessionController(this._initial);

  final AppSession _initial;

  @override
  AppSession build() => _initial;
}
