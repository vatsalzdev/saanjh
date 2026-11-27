import 'package:dementia_care/core/auth/active_actor.dart';
import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/utils/date_format.dart';
import 'package:dementia_care/data/models/alert_record.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/patient/application/patient_providers.dart';
import 'package:dementia_care/shared/widgets/app_card.dart';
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
    await ref
        .read(alertRepositoryProvider)
        .updateAlertState(
          patientId: patientId,
          alertId: alert.id,
          state: state,
          reviewedAt: DateTime.now(),
          reviewedBy: sampleCaregiverName,
        );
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
    final ThemeData theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            context.l10n.alertsTitle,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.alertActivityNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: 12),
          AsyncValueView<List<AlertRecord>>(
            value: ref.watch(patientAlertsProvider(patientId)),
            onRetry: () =>
                ref.invalidate(patientAlertsProvider(patientId)),
            builder: (List<AlertRecord> alerts) {
              if (alerts.isEmpty) {
                return Text(
                  context.l10n.alertsNone,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                );
              }
              return Column(
                children: <Widget>[
                  for (final AlertRecord alert in alerts)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: alert.state == AlertState.newAlert
                            ? AppColors.blushRose
                            : AppColors.surfaceLow,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            alertTypeName(context.l10n, alert.type),
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.l10n.alertMeta(
                              alertStateName(context.l10n, alert.state),
                              formatDate(context, alert.createdAt),
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.onSurfaceMuted,
                            ),
                          ),
                          if (alert.state != AlertState.reviewed) ...<Widget>[
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              key: Key('alert-action-${alert.id}'),
                              onPressed: () => _update(
                                context,
                                ref,
                                alert,
                                alert.state == AlertState.newAlert
                                    ? AlertState.acknowledged
                                    : AlertState.reviewed,
                              ),
                              icon: const Icon(Icons.task_alt_rounded),
                              label: Text(
                                alert.state == AlertState.newAlert
                                    ? context.l10n.acknowledgeButton
                                    : context.l10n.reviewButton,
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
