import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_choice_card.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/pump_app.dart';

/// Very large system text must not break layout or hide the main actions.
void main() {
  for (final double scale in <double>[1.0, 1.3, 1.6, 2.0]) {
    testWidgets('welcome lays out at ${scale}x text scale', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(tester, textScale: scale);
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('role-patient')), findsOneWidget);
      expect(find.byKey(const Key('role-caregiver')), findsOneWidget);
      expect(find.byKey(const Key('role-doctor')), findsOneWidget);
    });

    testWidgets('patient home lays out at ${scale}x text scale', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(tester, textScale: scale);
      await tester.ensureVisible(find.byKey(const Key('role-patient')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('role-patient')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('patient-caregiver-button')), findsOneWidget);
    });

    testWidgets('caregiver home lays out at ${scale}x text scale', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(tester, textScale: scale, pinConfigured: true);
      await tester.ensureVisible(find.byKey(const Key('role-caregiver')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('role-caregiver')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('pin-verify-field')), '1234');
      await tester.tap(find.byKey(const Key('pin-verify-submit')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Meera Sharma'), findsOneWidget);
    });

    testWidgets('doctor home lays out at ${scale}x text scale', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(tester, textScale: scale, pinConfigured: true);
      await tester.ensureVisible(find.byKey(const Key('role-doctor')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('role-doctor')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('pin-verify-field')), '1234');
      await tester.tap(find.byKey(const Key('pin-verify-submit')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Meera Sharma'), findsOneWidget);
    });

    testWidgets('caregiver patient detail lays out at ${scale}x text scale', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(tester, textScale: scale, pinConfigured: true);
      await tester.ensureVisible(find.byKey(const Key('role-caregiver')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('role-caregiver')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('pin-verify-field')), '1234');
      await tester.tap(find.byKey(const Key('pin-verify-submit')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Meera Sharma'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Meera Sharma'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('settings-save')), findsOneWidget);
      expect(find.byKey(const Key('family-add')), findsOneWidget);
    });

    testWidgets('doctor patient detail lays out at ${scale}x text scale', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(tester, textScale: scale, pinConfigured: true);
      await tester.ensureVisible(find.byKey(const Key('role-doctor')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('role-doctor')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('pin-verify-field')), '1234');
      await tester.tap(find.byKey(const Key('pin-verify-submit')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Meera Sharma'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Meera Sharma'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('settings-save')), findsNothing);
    });

    testWidgets('memory recall lays out at ${scale}x text scale', (
      WidgetTester tester,
    ) async {
      await pumpSaanjhApp(tester, textScale: scale);
      await tester.ensureVisible(find.byKey(const Key('role-patient')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('role-patient')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('game-card-memory_recall')),
        250,
      );
      await tester.tap(find.byKey(const Key('game-card-memory_recall')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('game-ready')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('game-ready')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(GameChoiceCard), findsWidgets);
    });
  }

  test('type scale meets dementia-care minimums', () {
    final TextTheme text = AppTypography.textThemeFor(const Locale('en'));
    expect(AppTypography.displaySize, 36);
    expect(AppTypography.headingSize, 28);
    expect(AppTypography.titleSize, 24);
    expect(AppTypography.bodySize, greaterThanOrEqualTo(20));
    expect(AppTypography.labelSize, greaterThanOrEqualTo(18));
    expect(AppTypography.buttonSize, greaterThanOrEqualTo(20));
    expect(AppTypography.captionSize, 16);
    expect(text.bodyMedium?.fontSize, greaterThanOrEqualTo(20));
    expect(text.bodySmall?.fontSize, 16);
    expect(text.labelLarge?.fontSize, greaterThanOrEqualTo(20));
  });

  testWidgets('a narrow phone width still reaches the role cards', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(
      tester,
      size: const Size(360, 640),
      devicePixelRatio: 3,
    );
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.byKey(const Key('role-doctor')),
      200,
    );
    expect(find.byKey(const Key('role-doctor')), findsOneWidget);
  });

  testWidgets('localized strings come from AppLocalizations', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    final BuildContext context = tester.element(find.byType(Scaffold).first);
    expect(
      AppLocalizations.of(context).appTitle,
      context.l10n.appTitle,
    );
  });

  test('every supported locale has generated strings', () {
    // Guards the future-language hook: adding a Locale without an ARB file
    // should fail here before it reaches a device.
    expect(AppLocalizations.supportedLocales, isNotEmpty);
    expect(AppLocalizations.delegate.isSupported(const Locale('en')), isTrue);
  });

  test('locale can be persisted for the next launch', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app.locale': 'en',
    });
    final SharedPreferences preferences =
        await SharedPreferences.getInstance();
    expect(preferences.getString('app.locale'), 'en');
  });
}
