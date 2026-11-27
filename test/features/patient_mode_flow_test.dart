import 'package:dementia_care/core/security/pin_service.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('a caregiver must set a PIN to leave Patient Mode', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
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
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('patient-caregiver-button')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.pinSetupTitle), findsOneWidget);
    await tester.enterText(find.byKey(const Key('pin-setup-field')), '1234');
    await tester.tap(find.byKey(const Key('pin-setup-submit')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.pinConfirmTitle), findsOneWidget);
    await tester.enterText(find.byKey(const Key('pin-setup-field')), '1234');
    await tester.tap(find.byKey(const Key('pin-setup-submit')));
    await tester.pumpAndSettle();

    // Leaving Patient Mode signs out to the role-selection screen.
    expect(find.byKey(const Key('role-caregiver')), findsOneWidget);
    expect(find.byKey(const Key('role-patient')), findsOneWidget);
  });

  testWidgets('an existing PIN is required and a wrong PIN is rejected', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester, pinConfigured: true);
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
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('patient-caregiver-button')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.pinVerifyTitle), findsOneWidget);

    await tester.enterText(find.byKey(const Key('pin-verify-field')), '9999');
    await tester.tap(find.byKey(const Key('pin-verify-submit')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.pinIncorrectRemaining(4)), findsOneWidget);
    expect(find.byKey(const Key('patient-caregiver-button')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('pin-verify-field')), '1234');
    await tester.tap(find.byKey(const Key('pin-verify-submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('role-caregiver')), findsOneWidget);
  });

  testWidgets('the caregiver can change the PIN from the dashboard', (
    WidgetTester tester,
  ) async {
    final InMemoryPinService pinService = InMemoryPinService();
    await pinService.setPin('1234');
    await pumpSaanjhApp(
      tester,
      pinConfigured: true,
      pinServiceOverride: pinService,
    );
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

    await tester.scrollUntilVisible(
      find.byKey(const Key('change-pin')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('change-pin')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('pin-verify-field')), '1234');
    await tester.tap(find.byKey(const Key('pin-verify-submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pin-setup-field')), '2468');
    await tester.tap(find.byKey(const Key('pin-setup-submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pin-setup-field')), '2468');
    await tester.tap(find.byKey(const Key('pin-setup-submit')));
    await tester.pumpAndSettle();

    expect((await pinService.verify('2468')).success, isTrue);
  });

  testWidgets('cancelling the PIN dialog stays in Patient Mode', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester, pinConfigured: true);
    await tester.ensureVisible(find.byKey(const Key('role-patient')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('role-patient')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('patient-caregiver-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('patient-caregiver-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('patient-caregiver-button')), findsOneWidget);
  });
}
