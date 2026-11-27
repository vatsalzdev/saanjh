import 'dart:async';

import 'package:dementia_care/core/audio/music_player.dart';
import 'package:dementia_care/core/audio/speech_service.dart';
import 'package:dementia_care/core/media/photo_picker.dart';
import 'package:dementia_care/core/security/pin_service.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/repositories/session_repository.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

const Map<String, String> _games = <String, String>{
  'memory_recall': 'Memory Recall',
  'who_is_this': 'Who Is This?',
  'whats_missing': 'What’s Missing?',
  'where_does_it_belong': 'Where Does It Belong?',
};

SampleData _sampleWithQuestions(int count) {
  final SampleData sample = SampleData.create();
  final CareSettings settings = sample.settingsByPatient[samplePatientMeeraId]!;
  sample.settingsByPatient[samplePatientMeeraId] = settings.copyWith(
    games: <GameType, GameSettings>{
      for (final MapEntry<GameType, GameSettings> entry
          in settings.games.entries)
        entry.key: entry.value.copyWith(questionsPerSession: count),
    },
  );
  return sample;
}

Future<void> _openPatientGame(WidgetTester tester, String gameId) async {
  await tester.ensureVisible(find.byKey(const Key('role-patient')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('role-patient')));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(find.byKey(Key('game-card-$gameId')), 250);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('game-card-$gameId')));
  await tester.pumpAndSettle();
}

Future<void> _resolveWithHint(WidgetTester tester) async {
  final Finder ready = find.byKey(const Key('game-ready'));
  if (ready.evaluate().isNotEmpty) {
    await tester.tap(ready);
    await tester.pumpAndSettle();
  }
  expect(find.byKey(const Key('game-hint')), findsOneWidget);
  await tester.tap(find.byKey(const Key('game-hint')));
  await tester.pumpAndSettle();
  expect(find.byKey(const Key('game-next')), findsOneWidget);
  expect(find.byKey(const Key('game-hint')), findsNothing);
}

class _SpySessionRepository implements SessionRepository {
  final List<GameSession> saved = <GameSession>[];
  bool failSaves = false;

  @override
  Future<void> saveSession(GameSession session) async {
    if (failSaves) {
      throw StateError('local storage unavailable');
    }
    saved.add(session);
  }

  @override
  Future<List<GameSession>> getSessionsForPatient(
    String patientId, {
    DateTime? from,
    DateTime? to,
  }) async {
    return saved.where((GameSession s) => s.patientId == patientId).toList();
  }

  @override
  Stream<List<GameSession>> watchSessionsForPatient(
    String patientId, {
    DateTime? from,
    DateTime? to,
  }) async* {
    yield await getSessionsForPatient(patientId);
  }

  @override
  Future<GameSession?> getLastSession(String patientId) async {
    final List<GameSession> items = await getSessionsForPatient(patientId);
    return items.isEmpty ? null : items.last;
  }

  @override
  Future<List<GameSession>> getPendingSessions() async => saved;

  @override
  Future<void> markSynced(String sessionId) async {}

  @override
  Future<void> markSyncFailed(String sessionId) async {}
}

class _ThrowingSpeechService implements SpeechService {
  @override
  Future<void> speak(String text) async => throw StateError('no speech engine');

  @override
  Future<void> stop() async {}
}

class _ThrowingMusicService implements MusicService {
  @override
  Future<void> dispose() async {}

  @override
  Future<void> pause() async => throw StateError('audio unavailable');

  @override
  Future<void> play(String assetPath) async =>
      throw StateError('audio unavailable');

  @override
  Future<void> resume() async => throw StateError('audio unavailable');

  @override
  Future<void> setVolume(double volume) async =>
      throw StateError('audio unavailable');

  @override
  Future<void> stop() async {}
}

class _ThrowingSetPinService extends InMemoryPinService {
  @override
  Future<void> setPin(String pin) async =>
      throw StateError('secure storage unavailable');
}

class _ThrowingVerifyPinService extends InMemoryPinService {
  @override
  Future<PinVerificationResult> verify(String pin) async =>
      throw StateError('secure storage unavailable');
}

class _ThrowingPhotoPicker implements PhotoPickerService {
  @override
  Future<String?> pickAndStore() async =>
      throw StateError('media storage unavailable');
}

void main() {
  group('assisted round flow', () {
    for (final MapEntry<String, String> game in _games.entries) {
      testWidgets('${game.value}: hint resolves, saves once and restarts', (
        WidgetTester tester,
      ) async {
        final _SpySessionRepository sessions = _SpySessionRepository();
        await pumpSaanjhApp(
          tester,
          sampleOverride: _sampleWithQuestions(1),
          sessionRepositoryOverride: sessions,
        );
        await _openPatientGame(tester, game.key);
        final AppLocalizations l10n = AppLocalizations.of(
          tester.element(find.byType(Scaffold).first),
        );

        await _resolveWithHint(tester);
        expect(find.text(l10n.feedbackAssisted), findsOneWidget);

        // Two taps before a frame are still only one saved session.
        final Finder next = find.byKey(const Key('game-next'));
        await tester.ensureVisible(next);
        await tester.pumpAndSettle();
        await tester.tap(next);
        await tester.tap(next);
        await tester.pumpAndSettle();

        expect(find.text(l10n.sessionSummaryTitle), findsOneWidget);
        expect(sessions.saved, hasLength(1));
        expect(sessions.saved.single.gameType.id, game.key);
        expect(
          sessions.saved.single.completionStatus,
          CompletionStatus.completed,
        );
        expect(sessions.saved.single.totalQuestions, 1);
        expect(sessions.saved.single.hintsUsed, 1);
        expect(sessions.saved.single.firstAttemptCorrect, 0);

        await tester.ensureVisible(find.text(l10n.startPlaying));
        await tester.tap(find.text(l10n.startPlaying));
        await tester.pumpAndSettle();
        expect(find.text(l10n.feedbackAssisted), findsNothing);

        final Finder restartedReady = find.byKey(const Key('game-ready'));
        if (restartedReady.evaluate().isNotEmpty) {
          expect(find.byKey(const Key('game-hint')), findsNothing);
        } else {
          expect(find.byKey(const Key('game-hint')), findsOneWidget);
        }

        await tester.tap(find.byKey(const Key('game-leave')));
        await tester.pumpAndSettle();
        expect(find.text(l10n.leaveGameTitle), findsOneWidget);
        await tester.tap(find.text(l10n.finishNowButton));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('patient-caregiver-button')),
          findsOneWidget,
        );
        expect(sessions.saved, hasLength(2));
        expect(
          sessions.saved.last.completionStatus,
          CompletionStatus.exitedEarly,
        );
      });
    }

    for (final MapEntry<String, String> game in _games.entries) {
      testWidgets('${game.value}: an unready game still records the exit', (
        WidgetTester tester,
      ) async {
        final _SpySessionRepository sessions = _SpySessionRepository();
        await pumpSaanjhApp(
          tester,
          sampleOverride: _sampleWithQuestions(0),
          sessionRepositoryOverride: sessions,
        );
        await _openPatientGame(tester, game.key);
        final AppLocalizations l10n = AppLocalizations.of(
          tester.element(find.byType(Scaffold).first),
        );

        expect(find.byKey(const Key('game-hint')), findsNothing);
        expect(find.text(l10n.homeButton), findsOneWidget);
        await tester.tap(find.text(l10n.homeButton));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('patient-caregiver-button')),
          findsOneWidget,
        );
        expect(sessions.saved, hasLength(1));
        expect(sessions.saved.single.gameType.id, game.key);
        expect(
          sessions.saved.single.completionStatus,
          CompletionStatus.exitedEarly,
        );
        expect(sessions.saved.single.totalQuestions, 0);
      });
    }

    testWidgets('hint completion shows a calm message when saving fails', (
      WidgetTester tester,
    ) async {
      final _SpySessionRepository sessions = _SpySessionRepository()
        ..failSaves = true;
      await pumpSaanjhApp(
        tester,
        sampleOverride: _sampleWithQuestions(1),
        sessionRepositoryOverride: sessions,
      );
      await _openPatientGame(tester, 'memory_recall');
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );

      await _resolveWithHint(tester);
      await tester.tap(find.byKey(const Key('game-next')));
      await tester.pumpAndSettle();

      expect(find.text(l10n.gameSaveError), findsOneWidget);
      expect(find.text(l10n.sessionSummaryTitle), findsNothing);
      expect(sessions.saved, isEmpty);
    });

    testWidgets('a failed save on leaving keeps the person in the game', (
      WidgetTester tester,
    ) async {
      final _SpySessionRepository sessions = _SpySessionRepository()
        ..failSaves = true;
      await pumpSaanjhApp(tester, sessionRepositoryOverride: sessions);
      await _openPatientGame(tester, 'memory_recall');
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );

      await tester.tap(find.byKey(const Key('game-leave')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.finishNowButton));
      await tester.pumpAndSettle();

      expect(find.text(l10n.gameSaveError), findsOneWidget);
      expect(find.byKey(const Key('patient-caregiver-button')), findsNothing);
      expect(find.byKey(const Key('game-leave')), findsOneWidget);
      expect(sessions.saved, isEmpty);
    });
  });

  group('local service failures', () {
    testWidgets('speech failure keeps the written instruction and stays calm', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(
        tester,
        speechServiceOverride: _ThrowingSpeechService(),
      );
      await _openPatientGame(tester, 'memory_recall');
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );

      await tester.tap(find.byKey(const Key('game-replay-instructions')));
      await tester.pumpAndSettle();

      expect(find.text(l10n.speechUnavailable), findsOneWidget);
      expect(find.byKey(const Key('game-ready')), findsOneWidget);
    });

    testWidgets('music failure shows a gentle note and leaves games usable', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(
        tester,
        musicServiceOverride: _ThrowingMusicService(),
      );
      await tester.ensureVisible(find.byKey(const Key('role-patient')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('role-patient')));
      await tester.pumpAndSettle();
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );

      await tester.ensureVisible(find.byKey(const Key('music-toggle')));
      await tester.tap(find.byKey(const Key('music-toggle')));
      await tester.pumpAndSettle();

      expect(find.text(l10n.musicStartError), findsOneWidget);
      expect(find.byKey(const Key('game-card-memory_recall')), findsOneWidget);
    });

    testWidgets('PIN setup storage failure stays in the dialog', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(tester, pinServiceOverride: _ThrowingSetPinService());
      await tester.ensureVisible(find.byKey(const Key('role-patient')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('role-patient')));
      await tester.pumpAndSettle();
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );

      await tester.ensureVisible(
        find.byKey(const Key('patient-caregiver-button')),
      );
      await tester.tap(find.byKey(const Key('patient-caregiver-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('pin-setup-field')), '1234');
      await tester.tap(find.byKey(const Key('pin-setup-submit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('pin-setup-field')), '1234');
      await tester.tap(find.byKey(const Key('pin-setup-submit')));
      await tester.pumpAndSettle();

      expect(find.text(l10n.pinStorageError), findsOneWidget);
      expect(find.text(l10n.pinConfirmTitle), findsOneWidget);
    });

    testWidgets('PIN check failure stays in the dialog', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(
        tester,
        pinConfigured: true,
        pinServiceOverride: _ThrowingVerifyPinService(),
      );
      await tester.ensureVisible(find.byKey(const Key('role-patient')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('role-patient')));
      await tester.pumpAndSettle();
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );

      await tester.ensureVisible(
        find.byKey(const Key('patient-caregiver-button')),
      );
      await tester.tap(find.byKey(const Key('patient-caregiver-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('pin-verify-field')), '1234');
      await tester.tap(find.byKey(const Key('pin-verify-submit')));
      await tester.pumpAndSettle();

      expect(find.text(l10n.pinCheckError), findsOneWidget);
      expect(find.text(l10n.pinVerifyTitle), findsOneWidget);
    });

    testWidgets('photo storage failure shows a gentle note', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(
        tester,
        pinConfigured: true,
        photoPickerServiceOverride: _ThrowingPhotoPicker(),
      );
      await tester.ensureVisible(find.byKey(const Key('role-caregiver')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('role-caregiver')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('pin-verify-field')), '1234');
      await tester.tap(find.byKey(const Key('pin-verify-submit')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Meera Sharma'));
      await tester.tap(find.text('Meera Sharma'));
      await tester.pumpAndSettle();
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );

      await tester.ensureVisible(find.byKey(const Key('family-add')));
      await tester.tap(find.byKey(const Key('family-add')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('family-photo-pick')));
      await tester.tap(find.byKey(const Key('family-photo-pick')));
      await tester.pumpAndSettle();

      expect(find.text(l10n.photoSaveError), findsOneWidget);
      expect(find.byKey(const Key('family-save')), findsOneWidget);
    });

    testWidgets('the family photo never announces the answer', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(tester, sampleOverride: _sampleWithQuestions(1));
      await _openPatientGame(tester, 'who_is_this');
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );

      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics &&
              widget.properties.image == true &&
              widget.properties.label == l10n.familyPhotoLabel,
        ),
        findsOneWidget,
      );
    });
  });
}
