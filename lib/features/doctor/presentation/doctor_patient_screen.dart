import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/features/caregiver/presentation/widgets/care_notes_section.dart';
import 'package:dementia_care/features/dashboard/presentation/patient_activity_section.dart';
import 'package:dementia_care/features/patient/application/patient_providers.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:dementia_care/shared/widgets/async_value_view.dart';
import 'package:dementia_care/shared/widgets/demo_data_banner.dart';
import 'package:dementia_care/shared/widgets/patient_detail_header.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Read-only activity review for an assigned doctor. No diagnosis, prognosis or
/// clinical scoring is shown.
class DoctorPatientScreen extends ConsumerWidget {
  const DoctorPatientScreen({super.key, required this.patientId});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Patient?> patient = ref.watch(
      patientProvider(patientId),
    );
    return AppScaffold(
      title: context.l10n.doctorTitle,
      actions: <Widget>[
        Semantics(
          button: true,
          label: context.l10n.backToPatients,
          child: IconButton(
            key: const Key('doctor-patient-back'),
            onPressed: () => context.go('/doctor'),
            tooltip: context.l10n.backToPatients,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
      ],
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: ColoredBox(
            color: AppColors.bgBase,
            child: AsyncValueView<Patient?>(
              value: patient,
              onRetry: () => ref.invalidate(patientProvider(patientId)),
              builder: (Patient? value) {
                if (value == null) {
                  return EmptyState(
                    icon: Icons.person_off_outlined,
                    title: context.l10n.caregiverPatientNotFound,
                    message: context.l10n.doctorPatientNote,
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const DemoDataBanner(),
                    const SizedBox(height: AppMetrics.s4),
                    PatientDetailHeader(patient: value),
                    const SizedBox(height: AppMetrics.s4),
                    AsyncValueView<CareSettings>(
                      value: ref.watch(patientSettingsProvider(patientId)),
                      onRetry: () => ref.invalidate(
                        patientSettingsProvider(patientId),
                      ),
                      builder: (CareSettings settings) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          PatientActivitySection(
                            patientId: patientId,
                            targetSessionsPerWeek:
                                settings.targetSessionsPerWeek,
                            showNote: false,
                          ),
                          const SizedBox(height: AppMetrics.s4),
                          const _DisclaimerCard(),
                          const SizedBox(height: AppMetrics.s4),
                          RecentSessionsSection(patientId: patientId),
                          const SizedBox(height: AppMetrics.s4),
                          CareNotesSection(
                            patientId: patientId,
                            readOnly: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _DisclaimerCard extends StatelessWidget {
  const _DisclaimerCard();

  @override
  Widget build(BuildContext context) {
    return BigCard(
      color: AppColors.bgSunken,
      child: Semantics(
        label: context.l10n.doctorPatientNote,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Icon(Icons.info_outline_rounded, color: AppColors.textPrimary),
            const SizedBox(width: AppMetrics.s4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.l10n.doctorPatientNote,
                    style: AppTypography.title,
                  ),
                  const SizedBox(height: AppMetrics.s2),
                  Text(
                    context.l10n.doctorChartsNote,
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
