import 'dart:io';

import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/reminiscence_image.dart';
import 'package:dementia_care/features/reminiscence/application/reminiscence_providers.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A calm, unscored gallery of familiar scenes. There are no questions,
/// timers or results here — only a slow, swipeable walk through memory.
class ReminiscenceGalleryScreen extends ConsumerStatefulWidget {
  const ReminiscenceGalleryScreen({super.key});

  @override
  ConsumerState<ReminiscenceGalleryScreen> createState() =>
      _ReminiscenceGalleryScreenState();
}

class _ReminiscenceGalleryScreenState
    extends ConsumerState<ReminiscenceGalleryScreen> {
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
    final String patientId = ref.watch(sessionControllerProvider).patientId ?? '';
    final List<ReminiscenceImage> custom =
        ref
            .watch(reminiscenceImagesProvider(patientId))
            .value
            ?.toList(growable: false) ??
        const <ReminiscenceImage>[];

    final List<String> captions = <String>[
      context.l10n.reminiscenceOldCinema,
      context.l10n.reminiscenceClassicCar,
      context.l10n.reminiscenceGarden,
      context.l10n.reminiscenceFood,
    ];
    final List<_GalleryPicture> pictures = <_GalleryPicture>[
      for (int index = 0; index < _assets.length; index += 1)
        _GalleryPicture(assetPath: _assets[index], caption: captions[index]),
      for (final ReminiscenceImage image in custom)
        _GalleryPicture(
          imagePath: image.imagePath,
          caption: image.caption.isEmpty
              ? context.l10n.reminiscencePersonalPicture
              : image.caption,
        ),
    ];
    final int safeIndex = pictures.isEmpty
        ? 0
        : _index.clamp(0, pictures.length - 1);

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
              itemCount: pictures.length,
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
                              label: pictures[index].caption,
                              child: pictures[index].assetPath != null
                                  ? Image.asset(
                                      pictures[index].assetPath!,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: imageLoadFallback,
                                    )
                                  : File(
                                            pictures[index].imagePath!,
                                          ).existsSync()
                                      ? Image.file(
                                          File(pictures[index].imagePath!),
                                          width: double.infinity,
                                          height: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: memoryPhotoFallback,
                                        )
                                      : const MemoryPhotoPlaceholder(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppMetrics.s4),
                      Semantics(
                        header: true,
                        child: Text(
                          pictures[index].caption,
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
            label: context.l10n.reminiscencePage(
              safeIndex + 1,
              pictures.length,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (int index = 0; index < pictures.length; index += 1)
                  Container(
                    key: Key('reminiscence-dot-$index'),
                    width: index == safeIndex ? 32 : 16,
                    height: AppMetrics.space1,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppMetrics.s1,
                    ),
                    decoration: BoxDecoration(
                      color: index == safeIndex
                          ? AppColors.primary
                          : AppColors.line,
                      borderRadius: BorderRadius.circular(
                        AppMetrics.pillRadius,
                      ),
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
            onPressed: pictures.isEmpty
                ? null
                : () => _controller.animateToPage(
                    (safeIndex + 1) % pictures.length,
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeInOut,
                  ),
          ),
          const SizedBox(height: AppMetrics.s3),
          SecondaryButton(
            key: const Key('manage-pictures-button'),
            label: context.l10n.managePicturesButton,
            icon: Icons.photo_library_outlined,
            onPressed: patientId.isEmpty
                ? null
                : () => context.go('/reminiscence/edit/$patientId'),
          ),
        ],
      ),
    );
  }
}

class _GalleryPicture {
  const _GalleryPicture({this.assetPath, this.imagePath, required this.caption});

  final String? assetPath;
  final String? imagePath;
  final String caption;
}
