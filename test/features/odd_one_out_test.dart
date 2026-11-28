import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/object_catalog.dart';
import 'package:dementia_care/features/games/presentation/odd_one_out_screen.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_motion.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  test('rounds come from the shared catalog and rotate the odd tile', () {
    final List<OddOneOutRound> rounds = buildOddOneOutRounds(count: 10);

    expect(rounds, hasLength(10));
    expect(
      rounds.every((OddOneOutRound round) => objectCatalog.contains(round.object)),
      isTrue,
    );
    expect(
      rounds.map((OddOneOutRound round) => round.oddIndex).toList(),
      <int>[0, 1, 2, 3, 0, 1, 2, 3, 0, 1],
    );
    expect(buildOddOneOutRounds(count: 0), isEmpty);
  });

  testWidgets('a slip dims and the right picture glows amber', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester, size: const Size(360, 640));
    final BuildContext context = tester.element(find.byType(Scaffold).first);
    final AppLocalizations l10n = AppLocalizations.of(context);

    GoRouter.of(context).go('/patient/game/${GameType.oddOneOut.id}');
    await tester.pumpAndSettle();

    final int oddIndex = buildOddOneOutRounds(count: 5).first.oddIndex;
    final int wrongIndex = (oddIndex + 1) % 4;
    expect(find.text(l10n.gameOddOneOutTitle), findsOneWidget);
    expect(find.byKey(Key('odd-one-out-tile-$oddIndex')), findsOneWidget);
    expect(find.byType(GameStagger), findsWidgets);

    await tester.tap(find.byKey(Key('odd-one-out-tile-$wrongIndex')));
    await tester.pumpAndSettle();
    final AnimatedOpacity dimmed = tester.widget<AnimatedOpacity>(
      find.descendant(
        of: find.byKey(Key('odd-one-out-tile-$wrongIndex')),
        matching: find.byType(AnimatedOpacity),
      ).first,
    );
    expect(dimmed.opacity, 0.5);

    await tester.tap(find.byKey(Key('odd-one-out-tile-$oddIndex')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.feedbackCorrect), findsOneWidget);

    final AnimatedContainer correctTile = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byKey(Key('odd-one-out-tile-$oddIndex')),
        matching: find.byType(AnimatedContainer),
      ).first,
    );
    final BoxDecoration decoration = correctTile.decoration! as BoxDecoration;
    expect(decoration.border?.top.color, AppColors.warning500);
    expect(
      decoration.boxShadow?.single.color,
      AppColors.warning500.withValues(alpha: 0.32),
    );
    expect(tester.takeException(), isNull);
  });
}
