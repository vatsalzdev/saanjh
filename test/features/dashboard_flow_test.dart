import 'package:dementia_care/features/games/presentation/widgets/game_choice_card.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

Future<void> openPatientGame(
  WidgetTester tester,
  String gameId,
) async {
  await tester.ensureVisible(find.byKey(const Key('role-patient')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('role-patient')));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(find.byKey(Key('game-card-$gameId')), 250);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('game-card-$gameId')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Memory Recall uses errorless feedback and a Next action', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    await openPatientGame(tester, 'memory_recall');

    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    );
    expect(find.text(l10n.gameMemoryRecallTitle), findsOneWidget);
    expect(find.byKey(const Key('game-ready')), findsOneWidget);

    await tester.tap(find.byKey(const Key('game-ready')));
    await tester.pumpAndSettle();

    // Try the options one at a time. There is no failure screen; one of them
    // will eventually reveal the answer and offer Next.
    bool foundNext = false;
    for (int attempt = 0; attempt < 4 && !foundNext; attempt += 1) {
      final Finder card = find
          .byWidgetPredicate(
            (Widget widget) =>
                widget is GameChoiceCard &&
                widget.interactive &&
                !widget.disabled,
          )
          .first;
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();
      foundNext = find.byKey(const Key('game-next')).evaluate().isNotEmpty;
    }

    expect(foundNext, isTrue);
    expect(find.text(l10n.feedbackTryAgain), findsNothing);
    expect(
      find.text(l10n.feedbackCorrect).evaluate().isNotEmpty ||
          find.text(l10n.feedbackAssisted).evaluate().isNotEmpty,
      isTrue,
    );
  });

  testWidgets('leaving a game asks first and returns to Patient Mode', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    await openPatientGame(tester, 'whats_missing');
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    );
    await tester.tap(find.byKey(const Key('game-leave')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.leaveGameTitle), findsOneWidget);
    await tester.tap(find.text(l10n.finishNowButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('patient-caregiver-button')), findsOneWidget);
  });

  testWidgets('system back follows the same leave flow and can be cancelled', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    await openPatientGame(tester, 'whats_missing');
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    );

    await Navigator.of(
      tester.element(find.byKey(const Key('game-leave'))),
    ).maybePop();
    await tester.pumpAndSettle();
    expect(find.text(l10n.leaveGameTitle), findsOneWidget);
    expect(find.byKey(const Key('game-ready')), findsOneWidget);

    await tester.tap(find.text(l10n.keepPlayingButton));
    await tester.pumpAndSettle();
    expect(find.text(l10n.leaveGameTitle), findsNothing);
    expect(find.byKey(const Key('game-ready')), findsOneWidget);

    await Navigator.of(
      tester.element(find.byKey(const Key('game-leave'))),
    ).maybePop();
    await tester.pumpAndSettle();
    expect(find.text(l10n.leaveGameTitle), findsOneWidget);
    await tester.tap(find.text(l10n.finishNowButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('patient-caregiver-button')), findsOneWidget);
  });

  testWidgets('Memory Recall replay keeps feedback and assistance intact', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    await openPatientGame(tester, 'memory_recall');
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    );

    final Set<String> observedLabels = tester
        .widgetList<GameChoiceCard>(
          find.byWidgetPredicate(
            (Widget widget) =>
                widget is GameChoiceCard && !widget.interactive,
          ),
        )
        .map((GameChoiceCard card) => card.label)
        .toSet();
    expect(observedLabels, isNotEmpty);

    await tester.tap(find.byKey(const Key('game-ready')));
    await tester.pumpAndSettle();

    final Iterable<GameChoiceCard> choices = tester.widgetList<GameChoiceCard>(
      find.byWidgetPredicate(
        (Widget widget) => widget is GameChoiceCard && widget.interactive,
      ),
    );
    final GameChoiceCard correct = choices.firstWhere(
      (GameChoiceCard card) => observedLabels.contains(card.label),
    );
    final GameChoiceCard wrong = choices.firstWhere(
      (GameChoiceCard card) => !observedLabels.contains(card.label),
    );

    await tester.tap(find.byKey(wrong.key!));
    await tester.pumpAndSettle();
    expect(find.text(l10n.feedbackTryAgain), findsOneWidget);

    await tester.tap(find.byKey(const Key('game-replay-instructions')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('game-ready')), findsNothing);
    expect(find.text(l10n.feedbackTryAgain), findsOneWidget);
    expect(
      tester.widget<GameChoiceCard>(find.byKey(wrong.key!)).disabled,
      isTrue,
    );

    await tester.tap(find.byKey(const Key('game-hint')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.feedbackAssisted), findsOneWidget);

    await tester.tap(find.byKey(const Key('game-replay-instructions')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('game-ready')), findsNothing);
    expect(find.text(l10n.feedbackAssisted), findsOneWidget);
    expect(
      tester.widget<GameChoiceCard>(find.byKey(correct.key!)).highlighted,
      isTrue,
    );

    await tester.tap(find.byKey(correct.key!));
    await tester.pumpAndSettle();
    expect(find.text(l10n.feedbackCorrect), findsOneWidget);
  });

  testWidgets('caregiver settings save and care notes can be added', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester, pinConfigured: true);
    await tester.ensureVisible(find.byKey(const Key('role-caregiver')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('role-caregiver')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pin-verify-field')), '1234');
    await tester.tap(find.byKey(const Key('pin-verify-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meera Sharma'));
    await tester.pumpAndSettle();

    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    );
    expect(find.text(l10n.overviewTitle), findsOneWidget);
    expect(find.text(l10n.chartActivityTitle), findsOneWidget);
    expect(find.text(l10n.chartAccuracyTitle), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('settings-still-mode')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-still-mode')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('settings-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-save')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.settingsSaved), findsOneWidget);

    // Let the settings snack bar finish so the next one is not queued behind it.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('note-field')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('note-field')),
      'Enjoyed the fruit game.',
    );
    await tester.ensureVisible(find.byKey(const Key('note-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('note-save')));
    await tester.pumpAndSettle();
    expect(find.text('Enjoyed the fruit game.'), findsOneWidget);
    expect(find.text(l10n.observationSaved), findsOneWidget);
  });

  testWidgets('doctor patient detail shows charts without editing controls', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester, pinConfigured: true);
    await tester.ensureVisible(find.byKey(const Key('role-doctor')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('role-doctor')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pin-verify-field')), '1234');
    await tester.tap(find.byKey(const Key('pin-verify-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meera Sharma'));
    await tester.pumpAndSettle();

    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    );
    expect(find.text(l10n.overviewTitle), findsOneWidget);
    expect(find.text(l10n.chartActivityTitle), findsOneWidget);
    expect(find.text(l10n.doctorPatientNote), findsOneWidget);
    expect(find.byKey(const Key('settings-save')), findsNothing);
    expect(find.byKey(const Key('note-save')), findsNothing);
  });
}
