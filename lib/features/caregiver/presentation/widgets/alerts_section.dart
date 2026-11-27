import 'package:dementia_care/core/auth/active_actor.dart';
import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/core/utils/date_format.dart';
import 'package:dementia_care/data/models/alert_record.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/patient/application/patient_providers.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:dementia_care/shared/widgets/async_value_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// In-app, activity-based alerts. Acknowledge and review only change the
/// in-app state; nothing is sent anywhere in this build.
class AlertsSection extends ConsumerWidget {
  const AlertsSection({super.key, required this.patientId});

  final String patientId;

  Future<void> _update(
    BuildContext context,
    WidgetRef ref,
    AlertRecord alert,
    AlertState state,
  ) async {
    final ActiveActor? actor = ref.read(activeActorProvider);
    if (actor == null || actor.role != UserRole.caregiver) {
      return;
    }
    try {
      await ref.read(alertRepositoryProvider).updateAlertState(
        patientId: patientId,
        alertId: alert.id,
        state: state,
        reviewedAt: DateTime.now(),
        reviewedBy: sampleCaregiverName,
      );
    } on Object {
      ref.invalidate(patientAlertsProvider(patientId));
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.errorGeneric)));
      return;
    }
    ref.invalidate(patientAlertsProvider(patientId));
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          state == AlertState.reviewed
              ? context.l10n.alertReviewed
              : context.l10n.alertAcknowledged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(context.l10n.alertsTitle, style: AppTypography.title),
          ),
          const SizedBox(height: AppMetrics.s1),
          Text(
            context.l10n.alertActivityNote,
            style: AppTypography.label.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppMetrics.s3),
          AsyncValueView<List<AlertRecord>>(
            value: ref.watch(patientAlertsProvider(patientId)),
            onRetry: () => ref.invalidate(patientAlertsProvider(patientId)),
            builder: (List<AlertRecord> alerts) {
              if (alerts.isEmpty) {
                return Text(
                  context.l10n.alertsNone,
                  style: AppTypography.label.copyWith(
                    color: AppColors.textSecondary,
                  ),
                );
              }
              return Column(
                children: <Widget>[
                  for (final AlertRecord alert in alerts)
                    Container(
                      margin: const EdgeInsets.only(bottom: AppMetrics.s3),
                      padding: const EdgeInsets.all(AppMetrics.s4),
                      decoration: BoxDecoration(
                        color: alert.state == AlertState.newAlert
                            ? AppColors.primary100
                            : AppColors.bgSunken,
                        borderRadius: BorderRadius.circular(
                          AppMetrics.inputRadius,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            alertTypeName(context.l10n, alert.type),
                            style: AppTypography.label,
                          ),
                          const SizedBox(height: AppMetrics.s1),
                          Text(
                            context.l10n.alertMeta(
                              alertStateName(context.l10n, alert.state),
                              formatDate(context, alert.createdAt),
                            ),
                            style: AppTypography.label.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (alert.state != AlertState.reviewed) ...<Widget>[
                            const SizedBox(height: AppMetrics.s3),
                            SecondaryButton(
                              key: Key('alert-action-${alert.id}'),
                              label: alert.state == AlertState.newAlert
                                  ? context.l10n.acknowledgeButton
                                  : context.l10n.reviewButton,
                              icon: Icons.task_alt_rounded,
                              onPressed: () => _update(
                                context,
                                ref,
                                alert,
                                alert.state == AlertState.newAlert
                                    ? AlertState.acknowledged
                                    : AlertState.reviewed,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
