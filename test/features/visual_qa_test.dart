import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/family_display_mode.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_choice_card.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_motion.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

const List<String> _gameIds = <String>[
  'memory_recall',
  'whats_missing',
  'where_does_it_belong',
  'who_is_this',
  'odd_one_out',
];

const Map<String, String> _nameByPortrait = <String, String>{
  portraitSon: 'Arjun',
  portraitDaughter: 'Ananya',
  portraitGrandson: 'Aarav',
  portraitWife: 'Sunita',
  portraitHusband: 'Ramesh',
};

SampleData _singleQuestionSample() {
  final SampleData sample = SampleData.create();
  final CareSettings settings = sample.settingsByPatient[samplePatientMeeraId]!;
  sample.settingsByPatient[samplePatientMeeraId] = settings.copyWith(
    familyDisplayMode: FamilyDisplayMode.name,
    games: <GameType, GameSettings>{
      for (final MapEntry<GameType, GameSettings> entry
          in settings.games.entries)
        entry.key: entry.value.copyWith(questionsPerSession: 1),
    },
  );
  return sample;
}

void expectImageFallbacks(WidgetTester tester) {
  for (final Image image in tester.widgetList<Image>(find.byType(Image))) {
    expect(image.errorBuilder, isNotNull, reason: 'bundled image fallback');
  }
}

void main() {
  testWidgets('Memory Lane is readable, cover-fitted and swipeable', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    await tester.tap(find.byKey(const Key('nav-memories')));
    await tester.pumpAndSettle();

    final BuildContext context = tester.element(find.byType(Scaffold).first);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Finder title = find.descendant(
      of: find.byType(AppBar),
      matching: find.text(l10n.memoryLaneTitle),
    );
    expect(title, findsOneWidget);
    expect(
      tester.widget<Text>(title).style?.color,
      AppColors.textPrimary,
    );
    expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);

    final PageView pageView = tester.widget<PageView>(
      find.byKey(const Key('reminiscence-page-view')),
    );
    expect(pageView.physics, isA<PageScrollPhysics>());
    expect(find.byType(InteractiveViewer), findsNothing);
    expectImageFallbacks(tester);

    final Finder image = find.byWidgetPredicate(
      (Widget widget) => widget is Image && widget.fit == BoxFit.cover,
    );
    expect(image, findsWidgets);
    final ClipRRect clip = tester.widget<ClipRRect>(
      find.ancestor(of: image.first, matching: find.byType(ClipRRect)),
    );
    expect(
      clip.borderRadius,
      BorderRadius.circular(AppMetrics.cardRadius),
    );
    final Text caption = tester.widget<Text>(
      find.text(l10n.reminiscenceOldCinema),
    );
    expect(caption.style?.fontSize, AppTypography.bodyLargeSize);
    expect(caption.style?.color, AppColors.ink);

    expect(
      find.bySemanticsLabel(l10n.reminiscencePage(1, 4)),
      findsOneWidget,
    );
    await tester.drag(
      find.byKey(const Key('reminiscence-page-view')),
      const Offset(-400, 0),
    );
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(l10n.reminiscencePage(2, 4)),
      findsOneWidget,
    );
    final double firstDotWidth = tester
        .getSize(find.byKey(const Key('reminiscence-dot-0')))
        .width;
    final double secondDotWidth = tester
        .getSize(find.byKey(const Key('reminiscence-dot-1')))
        .width;
    expect(secondDotWidth, greaterThan(firstDotWidth));
  });

  testWidgets('Who Is This? clips the real portrait and rewards the right name', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester, sampleOverride: _singleQuestionSample());
    await openGame(tester, 'who_is_this');

    final Finder portrait = find.byWidgetPredicate(
      (Widget widget) =>
          widget is Image && widget.fit == BoxFit.cover && widget.image is AssetImage,
    );
    expect(portrait, findsOneWidget);
    expect(find.byType(ClipOval), findsWidgets);
    expectImageFallbacks(tester);
    final String asset = (tester.widget<Image>(portrait).image as AssetImage).assetName;
    final String correctName = _nameByPortrait[asset]!;

    final Set<String> choiceLabels = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byWidgetPredicate(
              (Widget widget) =>
                  widget is Semantics && widget.properties.button == true,
            ),
            matching: find.byType(Text),
          ),
        )
        .map((Text text) => text.data ?? '')
        .toSet();
    final String wrongName = choiceLabels.firstWhere(
      (String label) => label != correctName && _nameByPortrait.containsValue(label),
    );

    await tester.tap(find.text(wrongName));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (Widget widget) => widget is Opacity && widget.opacity == 0.4,
      ),
      findsWidgets,
    );

    await tester.tap(find.text(correctName));
    await tester.pumpAndSettle();
    final BuildContext context = tester.element(find.byType(Scaffold).first);
    expect(
      find.text(AppLocalizations.of(context).feedbackCorrect),
      findsNWidgets(2),
    );

    final Finder selected = find.byWidgetPredicate(
      (Widget widget) =>
          widget is Semantics &&
          widget.properties.button == true &&
          widget.properties.selected == true,
    );
    expect(selected, findsOneWidget);
    final Material material = tester.widget<Material>(
      find.descendant(of: selected, matching: find.byType(Material)).first,
    );
    final RoundedRectangleBorder shape = material.shape! as RoundedRectangleBorder;
    expect(shape.side.color, AppColors.success);
    expect(shape.side.width, 4);
    expect(
      find.descendant(
        of: selected,
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).boxShadow?.any(
                  (BoxShadow shadow) =>
                      shadow.blurRadius == 18 && shadow.spreadRadius == 2,
                ) ==
                true,
      ),
      findsWidgets,
    );
  });

  testWidgets('What’s Missing keeps KidLearn cards and colored object discs', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(
      tester,
      sampleOverride: _singleQuestionSample(),
    );
    await openGame(tester, 'whats_missing');

    final Scaffold scaffold = tester.widget<Scaffold>(
      find.byType(Scaffold).first,
    );
    expect(scaffold.backgroundColor, AppColors.bgBase);

    await tester.tap(find.byKey(const Key('game-ready')));
    await tester.pumpAndSettle();

    final Finder card = find.byType(GameChoiceCard).first;
    final AnimatedContainer animated = tester.widget<AnimatedContainer>(
      find.descendant(of: card, matching: find.byType(AnimatedContainer)),
    );
    expect(
      (animated.decoration! as BoxDecoration).boxShadow,
      contains(AppMetrics.playfulShadow),
    );
    final Material material = tester.widget<Material>(
      find.descendant(of: card, matching: find.byType(Material)).first,
    );
    expect(material.color, AppColors.bgRaised);

    final Finder disc = find.descendant(
      of: card,
      matching: find.byWidgetPredicate(
        (Widget widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).shape == BoxShape.circle,
      ),
    );
    expect(disc, findsOneWidget);
    expect(
      ((tester.widget<Container>(disc).decoration! as BoxDecoration).color),
      AppColors.accent100,
    );

    final Wrap grid = tester.widget<Wrap>(
      find.ancestor(of: card, matching: find.byType(Wrap)).first,
    );
    expect(grid.spacing, AppMetrics.s4);
    expect(grid.runSpacing, AppMetrics.s4);
  });

  testWidgets('all five games keep gentle motion on a compact phone', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(
      tester,
      size: const Size(360, 640),
      sampleOverride: _singleQuestionSample(),
    );

    for (final String gameId in _gameIds) {
      GoRouter.of(
        tester.element(find.byType(Scaffold).first),
      ).go('/patient/game/$gameId');
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: gameId);
      expect(find.byType(GameEntrance), findsOneWidget, reason: gameId);
      expect(find.byType(GameStagger), findsWidgets, reason: gameId);
      expectImageFallbacks(tester);
    }
  });

  testWidgets('game tiles keep the chunky KidLearn shadow', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    await tester.tap(find.byKey(const Key('nav-games')));
    await tester.pumpAndSettle();
    final Finder shadows = find.byWidgetPredicate((Widget widget) {
      if (widget is! DecoratedBox) {
        return false;
      }
      final Decoration decoration = widget.decoration;
      return decoration is BoxDecoration &&
          decoration.boxShadow?.contains(AppMetrics.playfulShadow) == true;
    });
    expect(shadows, findsWidgets);
  });
}
