import 'package:dementia_care/features/patient/application/daily_mood.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/pump_app.dart';

String _key(DateTime day) =>
    'patient.dailyMood.v1.${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

void main() {
  test('a mood is stored per calendar day, device-locally', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences preferences =
        await SharedPreferences.getInstance();
    final DailyMoodService service = DailyMoodService(preferences);
    final DateTime day = DateTime(2026, 11, 28, 9);

    expect(service.moodFor(day), isNull);
    await service.save(DailyMood.happy, day: day);
    expect(service.moodFor(day), DailyMood.happy);
    expect(service.moodFor(day.add(const Duration(days: 1))), isNull);
    await service.save(DailyMood.okay, day: day);
    expect(service.moodFor(day), DailyMood.okay);
  });

  testWidgets('tapping a mood saves it without altering the games', (
    WidgetTester tester,
  ) async {
    final DateTime today = DateTime.now();
    await pumpSaanjhApp(tester);

    expect(find.byKey(const Key('daily-check-in')), findsOneWidget);
    await tester.tap(find.byKey(const Key('mood-happy')));
    await tester.pumpAndSettle();

    final SharedPreferences preferences =
        await SharedPreferences.getInstance();
    expect(preferences.getString(_key(today)), DailyMood.happy.name);
    expect(find.byKey(const Key('play-today-prompt')), findsOneWidget);
  });
}
