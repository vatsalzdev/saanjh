import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Soft amber notice for clearly labelled demo content.
class DemoBanner extends StatelessWidget {
  const DemoBanner({
    required this.title,
    required this.message,
    this.compact = false,
    super.key,
  });

  final String title;
  final String message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Semantics(
        container: true,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppMetrics.s4,
            vertical: AppMetrics.s2,
          ),
          decoration: BoxDecoration(
            color: AppColors.accent100,
            borderRadius: BorderRadius.circular(AppMetrics.pillRadius),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.info_outline_rounded,
                size: 26,
                color: AppColors.textPrimary,
              ),
              const SizedBox(width: AppMetrics.s2),
              Text(title, style: AppTypography.label),
            ],
          ),
        ),
      );
    }
    return Semantics(
      container: true,
      child: Container(
        width: double.infinity,
        padding: AppMetrics.cardPadding,
        decoration: BoxDecoration(
          color: AppColors.accent100,
          borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Icon(
              Icons.info_outline_rounded,
              size: 32,
              color: AppColors.textPrimary,
            ),
            const SizedBox(width: AppMetrics.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: AppTypography.title),
                  const SizedBox(height: AppMetrics.s1),
                  Text(
                    message,
                    style: AppTypography.label.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Localized convenience wrapper used by existing screens.
class DemoBannerLocalized extends StatelessWidget {
  const DemoBannerLocalized({this.compact = false, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return DemoBanner(
      title: compact
          ? context.l10n.demoDataLabel
          : context.l10n.demoDataBannerTitle,
      message: context.l10n.demoDataBannerBody,
      compact: compact,
    );
  }
}
