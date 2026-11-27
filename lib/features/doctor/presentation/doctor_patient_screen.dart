import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/features/caregiver/presentation/widgets/care_notes_section.dart';
import 'package:dementia_care/features/dashboard/presentation/patient_activity_section.dart';
import 'package:dementia_care/features/patient/application/patient_providers.dart';
import 'package:dementia_care/shared/widgets/app_card.dart';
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
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('doctor-patient-back'),
          onPressed: () => context.go('/doctor'),
          tooltip: context.l10n.backToPatients,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(context.l10n.doctorTitle),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
              child: AsyncValueView<Patient?>(
                value: patient,
                onRetry: () => ref.invalidate(patientProvider(patientId)),
                builder: (Patient? value) {
                  if (value == null) {
                    return EmptyStateView(
                      title: context.l10n.caregiverPatientNotFound,
                      body: context.l10n.doctorPatientNote,
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const DemoDataBanner(),
                      const SizedBox(height: 20),
                      PatientDetailHeader(patient: value),
                      const SizedBox(height: 16),
                      AsyncValueView<CareSettings>(
                        value: ref.watch(
                          patientSettingsProvider(patientId),
                        ),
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
                            const SizedBox(height: 16),
                            _DisclaimerCard(),
                            const SizedBox(height: 16),
                            RecentSessionsSection(patientId: patientId),
                            const SizedBox(height: 16),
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
      ),
    );
  }
}

class _DisclaimerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AppCard(
      color: AppColors.surfaceLow,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.deepBerry,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.l10n.doctorPatientNote,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.doctorChartsNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
