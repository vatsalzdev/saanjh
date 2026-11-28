import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// A rounded surface with the chunky offset shadow.
class BigCard extends StatelessWidget {
  const BigCard({
    required this.child,
    this.color = AppColors.surface,
    this.edge,
    this.onTap,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final Color color;
  final Color? edge;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Widget card = Container(
      padding: AppMetrics.cardPadding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
        boxShadow: AppMetrics.blockShadow(edge ?? AppColors.line),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return Semantics(
      label: semanticLabel,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppMetrics.largeCardRadius),
        child: card,
      ),
    );
  }
}

/// One of {red, blue, green, yellow}, consistent across all game screens.
class GameTile extends StatelessWidget {
  const GameTile({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.onTap,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $description',
      child: BigCard(
        edge: AppColors.gameEdge(color),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 104),
          child: Row(
            children: <Widget>[
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppMetrics.chipRadius),
                ),
                child: Icon(icon, size: 38, color: AppColors.ink),
              ),
              const SizedBox(width: AppMetrics.space2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: AppTypography.title),
                    const SizedBox(height: AppMetrics.s1),
                    Text(
                      description,
                      style: AppTypography.label.copyWith(color: AppColors.ink2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    required this.value,
    required this.label,
    required this.color,
    super.key,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $value',
      child: BigCard(
        color: AppColors.bgSunken,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              value,
              style: AppTypography.heading.copyWith(color: color),
            ),
            const SizedBox(height: AppMetrics.s1),
            Text(
              label,
              style: AppTypography.label.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$title. $message',
      child: Center(
        child: BigCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 56, color: AppColors.primary500),
              const SizedBox(height: AppMetrics.s4),
              Text(title, style: AppTypography.heading),
              const SizedBox(height: AppMetrics.s2),
              Text(
                message,
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              if (action != null) ...<Widget>[
                const SizedBox(height: AppMetrics.s6),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
