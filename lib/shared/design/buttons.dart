import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_motion.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// A block that drops 4px and switches to its short shadow for 120ms on press.
class BlockPress extends StatefulWidget {
  const BlockPress({
    required this.child,
    required this.edge,
    this.enabled = true,
    super.key,
  });

  final Widget child;
  final Color edge;
  final bool enabled;

  @override
  State<BlockPress> createState() => _BlockPressState();
}

class _BlockPressState extends State<BlockPress> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.of(context, AppMetrics.pressDuration),
      curve: AppMotion.curveOf(context, AppMotion.transition),
      transform: Matrix4.translationValues(
        0,
        _pressed ? AppMetrics.pressTranslateY : 0,
        0,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppMetrics.buttonRadius),
        boxShadow: _pressed
            ? AppMetrics.pressedShadow(widget.edge)
            : AppMetrics.blockShadow(widget.edge),
      ),
      child: GestureDetector(
        onTapDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: widget.enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: () => setState(() => _pressed = false),
        child: widget.child,
      ),
    );
  }
}

/// Large, unambiguous actions. Every button carries a semantics label so
/// TalkBack announces the action rather than an unlabelled shape.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel ?? label,
      button: true,
      enabled: onPressed != null,
      child: BlockPress(
        edge: AppColors.primaryEdge,
        enabled: onPressed != null,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            minimumSize: const Size(
              AppMetrics.primaryTarget,
              AppMetrics.primaryTarget,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppMetrics.space4,
            ),
            textStyle: AppTypography.button,
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            disabledBackgroundColor: AppColors.sunk,
            disabledForegroundColor: AppColors.ink2,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppMetrics.buttonRadius),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 28),
                const SizedBox(width: AppMetrics.space2),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          ),
        ),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel ?? label,
      button: true,
      enabled: onPressed != null,
      child: BlockPress(
        edge: AppColors.secondaryEdge,
        enabled: onPressed != null,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            minimumSize: const Size(
              AppMetrics.primaryTarget,
              AppMetrics.primaryTarget,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppMetrics.space4,
            ),
            textStyle: AppTypography.button,
            backgroundColor: AppColors.secondary,
            foregroundColor: AppColors.ink,
            disabledBackgroundColor: AppColors.sunk,
            disabledForegroundColor: AppColors.ink2,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppMetrics.buttonRadius),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 28),
                const SizedBox(width: AppMetrics.space2),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          ),
        ),
      ),
    );
  }
}

class DestructiveButton extends StatelessWidget {
  const DestructiveButton({
    required this.label,
    required this.onPressed,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel ?? label,
      button: true,
      enabled: onPressed != null,
      child: BlockPress(
        edge: AppColors.dangerEdge,
        enabled: onPressed != null,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            minimumSize: const Size(
              AppMetrics.primaryTarget,
              AppMetrics.primaryTarget,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppMetrics.space4,
            ),
            textStyle: AppTypography.button,
            backgroundColor: AppColors.danger,
            foregroundColor: AppColors.onPrimary,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppMetrics.buttonRadius),
            ),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}
