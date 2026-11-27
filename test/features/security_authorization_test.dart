import 'package:dementia_care/core/auth/app_session.dart';
import 'package:dementia_care/core/security/pin_service.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('direct caregiver route is blocked when signed out', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    final GoRouter router = GoRouter.of(
      tester.element(find.byType(Scaffold).first),
    );
    router.go('/caregiver');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('role-caregiver')), findsOneWidget);
  });

  testWidgets('direct doctor patient route is blocked when signed out', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    final GoRouter router = GoRouter.of(
      tester.element(find.byType(Scaffold).first),
    );
    router.go('/doctor/patient/$samplePatientMeeraId');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('role-patient')), findsOneWidget);
  });

  testWidgets('caregiver cannot open unassigned patient detail', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(
      tester,
      pinConfigured: true,
      initialSession: const AppSession.caregiver(),
    );
    final GoRouter router = GoRouter.of(
      tester.element(find.byType(Scaffold).first),
    );
    router.go('/caregiver/patient/$samplePatientKamlaId');
    await tester.pumpAndSettle();
    expect(find.text('Kamla Iyer'), findsNothing);
    expect(find.text('This patient is not available.'), findsOneWidget);
  });

  testWidgets('unknown game route does not open a game', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(
      tester,
      initialSession: const AppSession.patient(),
    );
    final GoRouter router = GoRouter.of(
      tester.element(find.byType(Scaffold).first),
    );
    router.go('/patient/game/not-a-real-game');
    await tester.pumpAndSettle();
    expect(find.text('This page is not here'), findsOneWidget);
  });

  testWidgets('PIN reset clears configured PIN on device', (tester) async {
    final pin = InMemoryPinService();
    await pin.setPin('1234');
    await pumpSaanjhApp(tester, pinServiceOverride: pin, pinConfigured: true);
    await tester.ensureVisible(find.byKey(const Key('role-caregiver')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('role-caregiver')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pin-forgot')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pin-reset-confirm')));
    await tester.pumpAndSettle();
    expect(await pin.hasPin(), isFalse);
  });
}


