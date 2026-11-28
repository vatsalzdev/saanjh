import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_motion.dart';
import 'package:dementia_care/shared/design/images.dart';
import 'package:material_ui/material_ui.dart';

/// A large, forgiving answer target. A slip only fades; the answer glows with
/// a check. There is no red, no X and no buzzer anywhere in the game.
class GameChoiceCard extends StatelessWidget {
  const GameChoiceCard({
    super.key,
    required this.label,
    required this.onTap,
    this.imageAssetPath,
    this.disabled = false,
    this.highlighted = false,
    this.imageSize = 96,
    this.imageBackgroundColor = AppColors.sunk,
    this.correctLabel,
    this.interactive = true,
    this.highlightColor = AppColors.primary,
  });

  final String label;
  final VoidCallback onTap;
  final String? imageAssetPath;
  final bool disabled;
  final bool highlighted;
  final double imageSize;
  final Color imageBackgroundColor;
  final String? correctLabel;
  final bool interactive;
  final Color highlightColor;

  /// Two gentle peaks across one 2.4s pass; no flashing.
  static double _glow(double value) {
    final double phase = (value * 2) % 1;
    return phase < 0.5 ? phase * 2 : (1 - phase) * 2;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final BorderRadius radius = BorderRadius.circular(AppMetrics.cardRadius);
    final bool faded = disabled && !highlighted;
    final bool reduced = MotionScope.reducedOf(context);

    Widget card = Semantics(
      button: interactive,
      enabled: interactive && !disabled,
      selected: highlighted,
      label: highlighted && correctLabel != null
          ? '$label. $correctLabel'
          : label,
      child: AnimatedContainer(
        duration: AppMotion.of(context, AppMotion.fast),
        curve: AppMotion.curveOf(context, AppMotion.transition),
        constraints: const BoxConstraints(minHeight: 120),
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: faded
              ? const <BoxShadow>[]
              : AppMetrics.blockShadow(AppColors.line),
        ),
        child: Opacity(
          opacity: faded ? 0.4 : 1,
          child: Material(
            color: AppColors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: highlighted
                  ? const BorderSide(color: AppColors.success, width: 4)
                  : const BorderSide(color: AppColors.line),
            ),
            child: InkWell(
              onTap: !interactive || disabled ? null : onTap,
              borderRadius: radius,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppMetrics.space2,
                  vertical: AppMetrics.space2,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (imageAssetPath != null) ...<Widget>[
                      ExcludeSemantics(
                        child: Container(
                          width: imageSize + AppMetrics.space3,
                          height: imageSize + AppMetrics.space3,
                          decoration: BoxDecoration(
                            color: imageBackgroundColor,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Image.asset(
                              imageAssetPath!,
                              width: imageSize,
                              height: imageSize,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.medium,
                              errorBuilder: imageLoadFallback,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppMetrics.space2),
                    ],
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: faded ? AppColors.ink2 : AppColors.ink,
                      ),
                    ),
                    if (highlighted) ...<Widget>[
                      const SizedBox(height: AppMetrics.space1),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 20,
                            color: AppColors.successEdge,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              correctLabel ?? '',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.successEdge,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (highlighted) {
      card = TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: AppMotion.of(context, const Duration(milliseconds: 2400)),
        curve: AppMotion.curveOf(context, AppMotion.transition),
        builder: (BuildContext context, double value, Widget? child) {
          final double strength = reduced ? 1 : _glow(value);
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.success.withValues(
                    alpha: 0.12 + 0.2 * strength,
                  ),
                  blurRadius: 18,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: child,
          );
        },
        child: card,
      );
    }
    return card;
  }
}

/// Responsive grid for answer cards. Keeps two or three large columns so
/// targets never become small on a phone.
class GameChoiceGrid extends StatelessWidget {
  const GameChoiceGrid({
    super.key,
    required this.children,
    this.maxColumns = 3,
  });

  final List<Widget> children;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double gap = AppMetrics.space2;
        final int columns = constraints.maxWidth >= 760 ? maxColumns : 2;
        final int effective = columns.clamp(1, children.length);
        final double width =
            (constraints.maxWidth - gap * (effective - 1)) / effective;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: <Widget>[
            for (final Widget child in children)
              SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
