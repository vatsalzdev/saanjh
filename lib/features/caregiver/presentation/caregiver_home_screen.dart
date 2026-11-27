import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/features/caregiver/application/caregiver_providers.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:dementia_care/shared/widgets/async_value_view.dart';
import 'package:dementia_care/shared/widgets/demo_data_banner.dart';
import 'package:dementia_care/shared/widgets/patient_summary_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Caregiver patient list. Only assigned patients are shown.
class CaregiverHomeScreen extends ConsumerWidget {
  const CaregiverHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Patient>> patients = ref.watch(
      caregiverPatientsProvider,
    );

    return AppScaffold(
      title: context.l10n.caregiverTitle,
      actions: <Widget>[
        Semantics(
          button: true,
          label: context.l10n.backToWelcome,
          child: IconButton(
            key: const Key('caregiver-back'),
            onPressed: () {
              ref.read(sessionControllerProvider.notifier).signOut();
              context.go('/');
            },
            tooltip: context.l10n.backToWelcome,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
      ],
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 940),
          child: ColoredBox(
            color: AppColors.bgBase,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const DemoDataBanner(),
                const SizedBox(height: AppMetrics.s6),
                Semantics(
                  header: true,
                  child: Text(
                    context.l10n.caregiverPatientsTitle,
                    style: AppTypography.heading,
                  ),
                ),
                const SizedBox(height: AppMetrics.s3),
                patients.when(
                  data: (List<Patient> items) => Semantics(
                    label: context.l10n.caregiverPatientCount(items.length),
                    child: _CountPill(
                      label: context.l10n.caregiverPatientCount(items.length),
                    ),
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (Object error, StackTrace stackTrace) =>
                      const SizedBox.shrink(),
                ),
                const SizedBox(height: AppMetrics.s4),
                AsyncValueView<List<Patient>>(
                  value: patients,
                  onRetry: () => ref.invalidate(caregiverPatientsProvider),
                  builder: (List<Patient> items) {
                    if (items.isEmpty) {
                      return EmptyState(
                        icon: Icons.people_outline_rounded,
                        title: context.l10n.noDataYet,
                        message: context.l10n.errorGeneric,
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (final Patient patient in items) ...<Widget>[
                          PatientSummaryCard(
                            patient: patient,
                            onTap: () => context.go(
                              '/caregiver/patient/${patient.id}',
                            ),
                          ),
                          const SizedBox(height: AppMetrics.s3),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppMetrics.s3),
                BigCard(
                  color: AppColors.bgSunken,
                  child: Semantics(
                    label: context.l10n.syncStatusTitle,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(
                          Icons.cloud_done_outlined,
                          size: 28,
                          color: AppColors.textPrimary,
                        ),
                        const SizedBox(width: AppMetrics.s4),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                context.l10n.syncStatusTitle,
                                style: AppTypography.title,
                              ),
                              const SizedBox(height: AppMetrics.s1),
                              Text(
                                context.l10n.syncStatusSample,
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
                ),
                const SizedBox(height: AppMetrics.s6),
                Text(
                  context.l10n.caregiverPreviewNote,
                  style: AppTypography.label.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppMetrics.s4,
        vertical: AppMetrics.s2,
      ),
      decoration: BoxDecoration(
        color: AppColors.accent100,
        borderRadius: BorderRadius.circular(AppMetrics.pillRadius),
      ),
      child: Text(
        label,
        style: AppTypography.label.copyWith(color: AppColors.textPrimary),
      ),
    );
  }
}
