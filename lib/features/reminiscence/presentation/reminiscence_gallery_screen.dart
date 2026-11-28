import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A calm, unscored gallery of familiar scenes. There are no questions,
/// timers or results here — only a slow, swipeable walk through memory.
class ReminiscenceGalleryScreen extends StatefulWidget {
  const ReminiscenceGalleryScreen({super.key});

  @override
  State<ReminiscenceGalleryScreen> createState() =>
      _ReminiscenceGalleryScreenState();
}

class _ReminiscenceGalleryScreenState
    extends State<ReminiscenceGalleryScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  static const List<String> _assets = <String>[
    'assets/images/reminiscence/old_cinema.png',
    'assets/images/reminiscence/classic_car.png',
    'assets/images/reminiscence/garden.png',
    'assets/images/reminiscence/traditional_food.png',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> captions = <String>[
      context.l10n.reminiscenceOldCinema,
      context.l10n.reminiscenceClassicCar,
      context.l10n.reminiscenceGarden,
      context.l10n.reminiscenceFood,
    ];

    return AppScaffold(
      title: context.l10n.memoryLaneTitle,
      navDestination: NavDestination.memories,
      showBackButton: true,
      onBack: () => context.go('/'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(context.l10n.reminiscenceIntro, style: AppTypography.body),
          const SizedBox(height: AppMetrics.s4),
          SizedBox(
            height: 420,
            child: PageView.builder(
              key: const Key('reminiscence-page-view'),
              controller: _controller,
              physics: const PageScrollPhysics(),
              itemCount: _assets.length,
              onPageChanged: (int index) => setState(() => _index = index),
              itemBuilder: (BuildContext context, int index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppMetrics.s1),
                child: BigCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppMetrics.space1),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.line, width: 4),
                            borderRadius: BorderRadius.circular(
                              AppMetrics.cardRadius,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppMetrics.cardRadius,
                            ),
                            child: Semantics(
                              image: true,
                              label: captions[index],
                              child: Image.asset(
                                _assets[index],
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: imageLoadFallback,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppMetrics.s4),
                      Semantics(
                        header: true,
                        child: Text(
                          captions[index],
                          style: AppTypography.bodyLarge.copyWith(
                            color: AppColors.ink,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppMetrics.space2),
          Semantics(
            label: context.l10n.reminiscencePage(_index + 1, _assets.length),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (int index = 0; index < _assets.length; index += 1)
                  Container(
                    key: Key('reminiscence-dot-$index'),
                    width: index == _index ? 32 : 16,
                    height: AppMetrics.space1,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppMetrics.s1,
                    ),
                    decoration: BoxDecoration(
                      color: index == _index
                          ? AppColors.primary
                          : AppColors.line,
                      borderRadius: BorderRadius.circular(AppMetrics.pillRadius),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppMetrics.space2),
          SecondaryButton(
            key: const Key('reminiscence-next'),
            label: context.l10n.nextPicture,
            icon: Icons.arrow_forward_rounded,
            onPressed: () => _controller.animateToPage(
              (_index + 1) % _assets.length,
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeInOut,
            ),
          ),
        ],
      ),
    );
  }
}
