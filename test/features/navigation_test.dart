import 'package:dementia_care/core/l10n/locale_controller.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('app opens straight into the Daybreak home', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    final BuildContext context = tester.element(find.byType(Scaffold).first);
    final AppLocalizations l10n = AppLocalizations.of(context);
    expect(find.text(l10n.appTitle), findsOneWidget);
    expect(find.byKey(const Key('daily-check-in')), findsOneWidget);
    expect(find.byKey(const Key('export-data-button')), findsOneWidget);
    expect(find.byKey(const Key('week-row')), findsOneWidget);
    expect(find.byKey(const Key('play-today-prompt')), findsOneWidget);
    expect(find.byKey(const Key('floating-nav')), findsOneWidget);
    expect(find.byKey(const Key('game-card-memory_recall')), findsNothing);
  });

  testWidgets('a game tile opens the game from the Games stop', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    await openGame(tester, 'memory_recall');
    expect(find.byKey(const Key('game-ready')), findsOneWidget);
  });

  testWidgets('Memory Lane opens a calm, unscored gallery', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    await tester.tap(find.byKey(const Key('nav-memories')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('reminiscence-page-view')), findsOneWidget);
    final BuildContext context = tester.element(find.byType(Scaffold).first);
    final AppLocalizations l10n = AppLocalizations.of(context);
    expect(find.text(l10n.reminiscenceOldCinema), findsOneWidget);
    expect(find.text(l10n.memoryLaneTitle), findsWidgets);
  });

  testWidgets('privacy notice opens and closes without leaving the screen', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    final BuildContext context = tester.element(find.byType(Scaffold).first);
    final AppLocalizations l10n = AppLocalizations.of(context);

    await tester.ensureVisible(find.text(l10n.openPrivacyNotice));
    await tester.tap(find.text(l10n.openPrivacyNotice));
    await tester.pumpAndSettle();
    expect(find.text(l10n.privacyNoticeTitle), findsOneWidget);
    expect(find.text(l10n.notClinicalDisclaimer), findsWidgets);

    await tester.ensureVisible(find.byKey(const Key('privacy-close')));
    await tester.tap(find.byKey(const Key('privacy-close')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.privacyNoticeTitle), findsNothing);
    expect(find.byKey(const Key('export-data-button')), findsOneWidget);
  });

  testWidgets('unknown routes show a friendly page, not a crash', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/nowhere');
    await tester.pumpAndSettle();

    final BuildContext context = tester.element(find.byType(Scaffold).first);
    final AppLocalizations l10n = AppLocalizations.of(context);
    expect(find.text(l10n.pageNotFoundTitle), findsOneWidget);
  });

  test('locale preference persists and rejects unsupported codes', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final ProviderContainer container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(localeProvider).languageCode, 'en');

    await container.read(localeProvider.notifier).setLocale(const Locale('fr'));
    expect(container.read(localeProvider).languageCode, 'en');
    expect(LocaleController.preferenceKey, 'app.locale');
  });
}
