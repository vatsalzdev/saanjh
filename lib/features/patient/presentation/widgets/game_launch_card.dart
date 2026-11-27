import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/object_catalog.dart';
import 'package:material_ui/material_ui.dart';

/// How a game is presented on Patient Home: one warm invitation or a quiet
/// shelf row. Both variants keep the same touch behaviour and semantics.
enum GameLaunchStyle { hero, shelf }

/// A large, calm entry point to one game. No scores, badges or streaks.
class GameLaunchCard extends StatelessWidget {
  const GameLaunchCard({
    super.key,
    required this.gameType,
    required this.accentColor,
    required this.onTap,
    this.style = GameLaunchStyle.shelf,
  });

  final GameType gameType;
  final Color accentColor;
  final VoidCallback onTap;
  final GameLaunchStyle style;

  @override
  Widget build(BuildContext context) {
    final bool isHero = style == GameLaunchStyle.hero;
    final BorderRadius radius = BorderRadius.circular(isHero ? 28 : 24);
    final String action = isHero
        ? context.l10n.startPlaying
        : context.l10n.openButton;

    return Semantics(
      button: true,
      label: '${gameTitle(context.l10n, gameType)}. $action',
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: AppColors.outlineVariant,
            width: isHero ? 2 : 1.5,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: isHero
              ? _HeroGameContent(
                  gameType: gameType,
                  accentColor: accentColor,
                )
              : _ShelfGameContent(
                  gameType: gameType,
                  accentColor: accentColor,
                ),
        ),
      ),
    );
  }
}

class _HeroGameContent extends StatelessWidget {
  const _HeroGameContent({
    required this.gameType,
    required this.accentColor,
  });

  final GameType gameType;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 640;
        final Widget words = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              gameTitle(context.l10n, gameType),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(
              gameDescription(context.l10n, gameType),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            ExcludeSemantics(
              child: IgnorePointer(
                child: FilledButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(context.l10n.startPlaying),
                ),
              ),
            ),
          ],
        );
        final Widget artwork = _HeroArtwork(
          gameType: gameType,
          accentColor: accentColor,
          height: wide ? 184 : 116,
        );

        if (wide) {
          return Padding(
            padding: const EdgeInsets.all(28),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(child: words),
                const SizedBox(width: 28),
                SizedBox(width: 280, child: artwork),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              words,
              const SizedBox(height: 22),
              artwork,
            ],
          ),
        );
      },
    );
  }
}

class _ShelfGameContent extends StatelessWidget {
  const _ShelfGameContent({
    required this.gameType,
    required this.accentColor,
  });

  final GameType gameType;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double artSize = constraints.maxWidth >= 520 ? 92 : 84;
        return Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              ExcludeSemantics(
                child: _ShelfArtwork(
                  gameType: gameType,
                  accentColor: accentColor,
                  size: artSize,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      gameTitle(context.l10n, gameType),
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      gameDescription(context.l10n, gameType),
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          context.l10n.openButton,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: AppColors.royalPlum,
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                          color: AppColors.royalPlum,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroArtwork extends StatelessWidget {
  const _HeroArtwork({
    required this.gameType,
    required this.accentColor,
    required this.height,
  });

  final GameType gameType;
  final Color accentColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final List<String> paths = switch (gameType) {
      GameType.memoryRecall => <String>[
          _objectAsset('chai_cup'),
          _objectAsset('flower'),
          _objectAsset('book'),
        ],
      GameType.whoIsThis => <String>[
          'assets/images/family/demo_priya.png',
          'assets/images/family/demo_arjun.png',
          'assets/images/family/demo_sunita.png',
        ],
      GameType.whatsMissing => <String>[
          _objectAsset('kettle'),
          _objectAsset('spoon'),
          _objectAsset('bowl'),
        ],
      GameType.whereDoesItBelong => <String>[
          _objectAsset('bed'),
          _objectAsset('lamp'),
          _objectAsset('chair'),
        ],
    };
    final double imageSize = height >= 160 ? 104 : 74;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: accentColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Center(
        child: ExcludeSemantics(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (final String path in paths) ...<Widget>[
                  Image.asset(path, width: imageSize, height: imageSize),
                  if (path != paths.last) SizedBox(width: imageSize * 0.12),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShelfArtwork extends StatelessWidget {
  const _ShelfArtwork({
    required this.gameType,
    required this.accentColor,
    required this.size,
  });

  final GameType gameType;
  final Color accentColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accentColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Center(
        child: switch (gameType) {
          GameType.memoryRecall => Image.asset(
              _objectAsset('chai_cup'),
              width: size * 0.64,
              height: size * 0.64,
            ),
          GameType.whoIsThis => ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Image.asset(
                'assets/images/family/demo_priya.png',
                width: size * 0.74,
                height: size * 0.74,
                fit: BoxFit.cover,
              ),
            ),
          GameType.whatsMissing => Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Image.asset(
                  _objectAsset('kettle'),
                  width: size * 0.28,
                  height: size * 0.28,
                ),
                SizedBox(width: size * 0.04),
                Image.asset(
                  _objectAsset('spoon'),
                  width: size * 0.28,
                  height: size * 0.28,
                ),
                SizedBox(width: size * 0.04),
                Container(
                  width: size * 0.26,
                  height: size * 0.26,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.outline, width: 2),
                  ),
                ),
              ],
            ),
          GameType.whereDoesItBelong => Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Image.asset(
                  _objectAsset('bed'),
                  width: size * 0.48,
                  height: size * 0.48,
                ),
                SizedBox(height: size * 0.04),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Image.asset(
                      _objectAsset('lamp'),
                      width: size * 0.2,
                      height: size * 0.2,
                    ),
                    SizedBox(width: size * 0.06),
                    Image.asset(
                      _objectAsset('chair'),
                      width: size * 0.2,
                      height: size * 0.2,
                    ),
                  ],
                ),
              ],
            ),
        },
      ),
    );
  }
}

String _objectAsset(String id) {
  return objectCatalog.firstWhere((object) => object.id == id).assetPath;
}
