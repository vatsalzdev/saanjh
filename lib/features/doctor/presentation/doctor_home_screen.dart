import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/features/doctor/application/doctor_providers.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:dementia_care/shared/widgets/async_value_view.dart';
import 'package:dementia_care/shared/widgets/demo_data_banner.dart';
import 'package:dementia_care/shared/widgets/patient_summary_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Doctor area. Only assigned patients are shown; all patient data is read-only.
class DoctorHomeScreen extends ConsumerWidget {
  const DoctorHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Patient>> patients = ref.watch(doctorPatientsProvider);

    return AppScaffold(
      title: context.l10n.doctorTitle,
      actions: <Widget>[
        Semantics(
          button: true,
          label: context.l10n.backToWelcome,
          child: IconButton(
            key: const Key('doctor-back'),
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
                    context.l10n.doctorPatientsTitle,
                    style: AppTypography.heading,
                  ),
                ),
                const SizedBox(height: AppMetrics.s3),
                patients.when(
                  data: (List<Patient> items) => Semantics(
                    label: context.l10n.assignedPatientCount(items.length),
                    child: _CountPill(
                      label: context.l10n.assignedPatientCount(items.length),
                    ),
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (Object error, StackTrace stackTrace) =>
                      const SizedBox.shrink(),
                ),
                const SizedBox(height: AppMetrics.s4),
                AsyncValueView<List<Patient>>(
                  value: patients,
                  onRetry: () => ref.invalidate(doctorPatientsProvider),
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
                              '/doctor/patient/${patient.id}',
                            ),
                          ),
                          const SizedBox(height: AppMetrics.s3),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppMetrics.s6),
                Text(
                  context.l10n.doctorPreviewNote,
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
