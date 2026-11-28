import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/sync_status.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('week row and game tiles fit a 360x640 phone', (
    WidgetTester tester,
  ) async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day, 9);
    final SampleData sample = SampleData.create(now: now);
    sample.sessions.add(
      GameSession(
        sessionId: 'today-session',
        patientId: samplePatientMeeraId,
        gameType: GameType.memoryRecall,
        startTime: today,
        endTime: today.add(const Duration(minutes: 5)),
        durationSeconds: 300,
        difficulty: Difficulty.easy,
        totalQuestions: 1,
        firstAttemptCorrect: 1,
        incorrectAttempts: 0,
        hintsUsed: 0,
        completionStatus: CompletionStatus.completed,
        syncStatus: SyncStatus.pending,
      ),
    );

    await pumpSaanjhApp(
      tester,
      size: const Size(360, 640),
      sampleOverride: sample,
    );

    final BuildContext context = tester.element(find.byType(Scaffold).first);
    final AppLocalizations l10n = AppLocalizations.of(context);

    expect(find.byKey(const Key('week-row')), findsOneWidget);
    expect(find.text(l10n.playTodaysGame), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('nav-games')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('game-card-odd_one_out')), findsOneWidget);
    final GameTile oddTile = tester.widget<GameTile>(
      find.byKey(const Key('game-card-odd_one_out')),
    );
    expect(oddTile.color, AppColors.gameOddOneOut);
    expect(tester.takeException(), isNull);
  });
}
