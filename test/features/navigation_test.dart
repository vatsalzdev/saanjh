import 'package:dementia_care/core/l10n/locale_controller.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('welcome screen shows all three entry points and demo notice', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    final BuildContext context = tester.element(find.byType(Scaffold).first);
    final AppLocalizations l10n = AppLocalizations.of(context);
    expect(find.text(l10n.appTitle), findsOneWidget);
    expect(find.text(l10n.demoDataBannerTitle), findsOneWidget);
    expect(find.text(l10n.patientRoleTitle), findsOneWidget);
    expect(find.text(l10n.caregiverRoleTitle), findsOneWidget);
    expect(find.text(l10n.doctorRoleTitle), findsOneWidget);
  });

  testWidgets('patient entry opens the calm patient home', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    await tester.ensureVisible(find.byKey(const Key('role-patient')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('role-patient')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Meera Sharma'), findsWidgets);
    expect(find.byKey(const Key('patient-caregiver-button')), findsOneWidget);
    expect(find.byKey(const Key('game-card-memory_recall')), findsOneWidget);
    expect(find.byKey(const Key('game-card-who_is_this')), findsOneWidget);
    expect(find.byKey(const Key('game-card-whats_missing')), findsOneWidget);
    expect(find.byKey(const Key('game-card-where_does_it_belong')), findsOneWidget);
  });

  testWidgets('caregiver entry shows only assigned patients', (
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
    expect(find.text('Meera Sharma'), findsOneWidget);
    expect(find.text('Ravi Verma'), findsOneWidget);
    expect(find.text('Kamla Iyer'), findsNothing);
  });

  testWidgets('doctor entry shows only assigned patients', (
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
    expect(find.text('Meera Sharma'), findsOneWidget);
    expect(find.text('Ravi Verma'), findsOneWidget);
    expect(find.text('Kamla Iyer'), findsNothing);
  });

  testWidgets('back buttons return to the welcome screen', (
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
    await tester.tap(find.byKey(const Key('caregiver-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('role-patient')), findsOneWidget);
  });

  testWidgets('privacy notice opens and closes without leaving the screen', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    final BuildContext context = tester.element(find.byType(Scaffold).first);
    final AppLocalizations l10n = AppLocalizations.of(context);

    await tester.ensureVisible(find.text(l10n.openPrivacyNotice));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.openPrivacyNotice));
    await tester.pumpAndSettle();
    expect(find.text(l10n.privacyNoticeTitle), findsOneWidget);
    expect(find.text(l10n.notClinicalDisclaimer), findsWidgets);

    await tester.ensureVisible(find.text(l10n.closeButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.closeButton));
    await tester.pumpAndSettle();
    expect(find.text(l10n.privacyNoticeTitle), findsNothing);
    expect(find.byKey(const Key('role-patient')), findsOneWidget);
  });

  testWidgets('unknown routes show a friendly page, not a crash', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    // Navigate the active router to an unknown path.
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
