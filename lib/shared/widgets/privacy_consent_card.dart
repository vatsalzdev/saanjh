import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:material_ui/material_ui.dart';

/// First-run prompt shown on Patient Home until the notice is acknowledged.
class PrivacyConsentCard extends StatelessWidget {
  const PrivacyConsentCard({required this.onReview, super.key});

  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BigCard(
      key: const Key('privacy-consent-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.privacy_tip_outlined,
                size: 32,
                color: AppColors.primary500,
              ),
              const SizedBox(width: AppMetrics.s3),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(l10n.privacyConsentTitle, style: AppTypography.title),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppMetrics.s3),
          Text(l10n.privacyConsentBody, style: AppTypography.body),
          const SizedBox(height: AppMetrics.s3),
          _ConsentPoint(text: l10n.privacyConsentPointLocal),
          _ConsentPoint(text: l10n.privacyConsentPointPhotos),
          _ConsentPoint(text: l10n.privacyConsentPointControl),
          const SizedBox(height: AppMetrics.s4),
          PrimaryButton(
            key: const Key('privacy-consent-review'),
            label: l10n.privacyConsentReview,
            icon: Icons.arrow_forward_rounded,
            onPressed: onReview,
          ),
        ],
      ),
    );
  }
}

class _ConsentPoint extends StatelessWidget {
  const _ConsentPoint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppMetrics.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.check_circle_outline,
              size: 26,
              color: AppColors.primary500,
            ),
          ),
          const SizedBox(width: AppMetrics.s2),
          Expanded(child: Text(text, style: AppTypography.label)),
        ],
      ),
    );
  }
}
