import 'package:dementia_care/core/theme/app_motion.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_motion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('game entrance completes with no ticking animation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MotionScope(
          child: GameEntrance(child: SizedBox(width: 120, height: 120)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.binding.transientCallbackCount, 0);
    expect(find.byType(Opacity), findsOneWidget);
  });

  testWidgets('reduced motion collapses the entrance to zero duration', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: const MaterialApp(
          home: MotionScope(
            child: GameEntrance(child: SizedBox(width: 120, height: 120)),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.binding.transientCallbackCount, 0);
  });
}
