import 'package:dementia_care/core/auth/app_session.dart';
import 'package:dementia_care/data/models/user_gender.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('a fresh device opens onboarding with only three questions', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester, initialSession: const AppSession());
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    );

    expect(find.byKey(const Key('profile-name-field')), findsOneWidget);
    expect(find.byKey(const Key('profile-age-field')), findsNothing);
    expect(find.byKey(const Key('profile-gender-female')), findsNothing);
    for (int index = 0; index < 3; index += 1) {
      expect(find.byKey(Key('onboarding-pill-$index')), findsOneWidget);
    }
    expect(find.text(l10n.onboardingPrivacyNote), findsOneWidget);
    expect(find.text(l10n.onboardingTitle), findsOneWidget);

    await tester.enterText(find.byKey(const Key('profile-name-field')), 'Meera');
    await tester.tap(find.byKey(const Key('profile-save-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profile-age-field')), findsOneWidget);
    expect(find.byKey(const Key('profile-name-field')), findsNothing);

    await tester.enterText(find.byKey(const Key('profile-age-field')), '72');
    await tester.tap(find.byKey(const Key('profile-save-button')));
    await tester.pumpAndSettle();
    for (final UserGender gender in UserGender.values) {
      expect(find.byKey(Key('profile-gender-${gender.id}')), findsOneWidget);
    }
  });

  testWidgets('onboarding rejects missing names and unrealistic ages', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester, initialSession: const AppSession());
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    );

    await tester.tap(find.byKey(const Key('profile-save-button')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.onboardingNameError), findsOneWidget);

    await tester.enterText(find.byKey(const Key('profile-name-field')), 'Meera');
    await tester.tap(find.byKey(const Key('profile-save-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('profile-age-field')), '3');
    await tester.tap(find.byKey(const Key('profile-save-button')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.onboardingAgeError), findsOneWidget);
  });

  testWidgets('onboarding saves a profile, builds a family and opens home', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester, initialSession: const AppSession());
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    );

    await tester.enterText(find.byKey(const Key('profile-name-field')), 'Meera');
    await tester.tap(find.byKey(const Key('profile-save-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('profile-age-field')), '72');
    await tester.tap(find.byKey(const Key('profile-save-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-gender-female')));
    await tester.tap(find.byKey(const Key('profile-save-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('daily-check-in')), findsOneWidget);
    expect(find.textContaining('Meera'), findsWidgets);
    expect(find.text(l10n.playTodaysGame), findsOneWidget);
  });

  testWidgets('editing age rebuilds the generated family', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    );

    await tester.tap(find.byKey(const Key('profile-button')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.relationshipHusband), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile-edit-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('profile-age-field')), '12');
    await tester.tap(find.byKey(const Key('profile-save-button')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.relationshipMother), findsOneWidget);
    expect(find.text(l10n.relationshipBrother), findsOneWidget);
    expect(find.text(l10n.relationshipHusband), findsNothing);
  });

  testWidgets('deleting a profile wipes it and returns to onboarding', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    );

    await tester.tap(find.byKey(const Key('mood-happy')));
    await tester.pumpAndSettle();
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getKeys().where(
        (String key) => key.startsWith('patient.dailyMood.v1'),
      ),
      isNotEmpty,
    );

    await tester.tap(find.byKey(const Key('profile-button')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('profile-delete-button')));
    await tester.tap(find.byKey(const Key('profile-delete-button')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.profileDeleteConfirmBody), findsOneWidget);

    await tester.tap(find.text(l10n.deleteButton).last);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('profile-name-field')), findsOneWidget);
    expect(find.byKey(const Key('daily-check-in')), findsNothing);
    expect(
      preferences.getKeys().where(
        (String key) => key.startsWith('patient.dailyMood.v1'),
      ),
      isEmpty,
    );
  });
}
