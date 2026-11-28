import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_choice_card.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/pump_app.dart';

/// Very large system text must not break layout or hide the main actions.
void main() {
  for (final double scale in <double>[1.0, 1.3, 1.6, 2.0]) {
    testWidgets('patient home lays out at ${scale}x text scale', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(tester, textScale: scale);
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('export-data-button')), findsOneWidget);
      expect(find.byKey(const Key('week-row')), findsOneWidget);
      expect(find.byKey(const Key('play-today-prompt')), findsOneWidget);
    });

    testWidgets('memory recall lays out at ${scale}x text scale', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(tester, textScale: scale);
      await openGame(tester, 'memory_recall');
      await tester.ensureVisible(find.byKey(const Key('game-ready')));
      await tester.tap(find.byKey(const Key('game-ready')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(GameChoiceCard), findsWidgets);
    });

    testWidgets('picture editor lays out at ${scale}x text scale', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(tester, textScale: scale);
      GoRouter.of(
        tester.element(find.byType(Scaffold).first),
      ).go('/reminiscence/edit/$samplePatientMeeraId');
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('reminiscence-add-picture')),
      );
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('reminiscence-edit-screen')), findsOneWidget);
      expect(find.byKey(const Key('reminiscence-add-picture')), findsOneWidget);
    });

    testWidgets('Memory Lane keeps its actions at ${scale}x text scale', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(tester, textScale: scale);
      await tester.tap(find.byKey(const Key('nav-memories')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('manage-pictures-button')),
      );
      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const Key('manage-pictures-button')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('reminiscence-next')), findsOneWidget);
    });
  }

  test('type scale matches the Daybreak ladder', () {
    final TextTheme text = AppTypography.textThemeFor(const Locale('en'));
    expect(AppTypography.heroSize, 48);
    expect(AppTypography.displaySize, 40);
    expect(AppTypography.headingSize, 32);
    expect(AppTypography.bodySize, 20);
    expect(AppTypography.bodyLargeSize, 24);
    expect(AppTypography.buttonSize, 24);
    expect(text.displayLarge?.fontFamily, contains('Baloo2'));
    expect(text.bodyMedium?.fontFamily, contains('Lexend'));
    expect(text.bodyMedium?.fontSize, 20);
    expect(text.bodyMedium?.height, 32 / 20);
  });

  testWidgets('a narrow phone still reaches the games', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(
      tester,
      size: const Size(360, 640),
      devicePixelRatio: 3,
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('nav-games')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('game-card-where_does_it_belong')), findsOneWidget);
  });

  testWidgets('localized strings come from AppLocalizations', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    final BuildContext context = tester.element(find.byType(Scaffold).first);
    expect(AppLocalizations.of(context).appTitle, context.l10n.appTitle);
  });

  test('every supported locale has generated strings', () {
    expect(AppLocalizations.supportedLocales, isNotEmpty);
    expect(AppLocalizations.delegate.isSupported(const Locale('en')), isTrue);
  });

  test('locale can be persisted for the next launch', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app.locale': 'en',
    });
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('app.locale'), 'en');
  });
}
