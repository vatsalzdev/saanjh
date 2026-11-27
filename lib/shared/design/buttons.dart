import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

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
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size(
            AppMetrics.primaryTarget,
            AppMetrics.primaryTarget,
          ),
          textStyle: AppTypography.button,
        ),
        child: Row(
  mainAxisSize: MainAxisSize.min,
  children: <Widget>[
    if (icon != null) ...<Widget>[
      Icon(icon, size: 28),
      const SizedBox(width: AppMetrics.s3),
    ],
    Flexible(
      child: Text(
        label,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  ],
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
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(
            AppMetrics.secondaryTarget,
            AppMetrics.secondaryTarget,
          ),
          textStyle: AppTypography.label,
        ),
        child: Row(
  mainAxisSize: MainAxisSize.min,
  children: <Widget>[
    if (icon != null) ...<Widget>[
      Icon(icon, size: 26),
      const SizedBox(width: AppMetrics.s2),
    ],
    Flexible(
      child: Text(
        label,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  ],
),
      ),
    );
  }
}

/// Reserved for irreversible actions only; terracotta, never saturated red.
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
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.danger500,
          foregroundColor: AppColors.textInverse,
          minimumSize: const Size(
            AppMetrics.secondaryTarget,
            AppMetrics.secondaryTarget,
          ),
          textStyle: AppTypography.button,
        ),
        child: Text(label),
      ),
    );
  }
}
