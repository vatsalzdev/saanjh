import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// A large, forgiving answer target. There is no red "wrong" state: missed
/// options simply become quiet and unavailable.
class GameChoiceCard extends StatelessWidget {
  const GameChoiceCard({
    super.key,
    required this.label,
    required this.onTap,
    this.imageAssetPath,
    this.disabled = false,
    this.highlighted = false,
    this.imageSize = 96,
    this.correctLabel,
    this.interactive = true,
  });

  final String label;
  final VoidCallback onTap;
  final String? imageAssetPath;
  final bool disabled;
  final bool highlighted;
  final double imageSize;
  final String? correctLabel;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final BorderRadius radius = BorderRadius.circular(22);
    final Color background = highlighted
        ? AppColors.brightLavender
        : theme.colorScheme.surfaceContainerLow;
    final Color border = highlighted
        ? AppColors.royalPlum
        : AppColors.outlineVariant;

    return Semantics(
      button: interactive,
      enabled: interactive && !disabled,
      selected: highlighted,
      label: highlighted && correctLabel != null
          ? '$label. $correctLabel'
          : label,
      child: Opacity(
        opacity: disabled && !highlighted ? 0.55 : 1,
        child: Material(
          color: background,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: border, width: highlighted ? 3 : 1.5),
          ),
          child: InkWell(
            onTap: !interactive || disabled ? null : onTap,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (imageAssetPath != null) ...<Widget>[
                    ExcludeSemantics(
                      child: Image.asset(
                        imageAssetPath!,
                        width: imageSize,
                        height: imageSize,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: disabled && !highlighted
                          ? AppColors.onSurfaceMuted
                          : AppColors.deepBerry,
                    ),
                  ),
                  if (highlighted) ...<Widget>[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.visibility_outlined,
                          size: 20,
                          color: AppColors.royalPlum,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            correctLabel ?? '',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.royalPlum,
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
    );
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
        const double gap = 14;
        final int columns = constraints.maxWidth >= 760
            ? maxColumns
            : constraints.maxWidth >= 520
            ? 2
            : 2;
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
