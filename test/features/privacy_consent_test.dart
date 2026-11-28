import 'package:dementia_care/core/privacy/privacy_consent_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('first-run privacy consent is required and persists', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final service = PrivacyConsentService(prefs);
    expect(service.hasAcknowledgedPrivacyNotice, isFalse);

    await pumpSaanjhApp(tester, privacyAcknowledged: false);
    expect(find.byKey(const Key('privacy-consent-card')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('privacy-consent-review')));
    await tester.tap(find.byKey(const Key('privacy-consent-review')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('privacy-acknowledge')));
    await tester.tap(find.byKey(const Key('privacy-acknowledge')));
    await tester.pumpAndSettle();

    final persisted = (await SharedPreferences.getInstance())
        .getBool(PrivacyConsentService.privacyNoticeAcknowledgedKey);
    expect(persisted, isTrue);

    // Simulate restart with persisted prefs.
    await pumpSaanjhApp(tester, privacyAcknowledged: persisted ?? false);
    expect(find.byKey(const Key('privacy-consent-card')), findsNothing);
  });

  testWidgets('the privacy notice opens directly from patient home', (tester) async {
    await pumpSaanjhApp(tester, privacyAcknowledged: false);
    await tester.ensureVisible(find.byKey(const Key('privacy-consent-review')));
    await tester.tap(find.byKey(const Key('privacy-consent-review')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('privacy-acknowledge')), findsOneWidget);
    expect(find.byKey(const Key('export-data-button')), findsOneWidget);
  });
}
