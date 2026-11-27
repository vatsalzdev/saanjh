import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/security/pin_dialogs.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/features/caregiver/presentation/widgets/alerts_section.dart';
import 'package:dementia_care/features/caregiver/presentation/widgets/care_notes_section.dart';
import 'package:dementia_care/features/dashboard/presentation/patient_activity_section.dart';
import 'package:dementia_care/features/family/presentation/family_section.dart';
import 'package:dementia_care/features/patient/application/patient_providers.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:dementia_care/shared/widgets/async_value_view.dart';
import 'package:dementia_care/shared/widgets/demo_data_banner.dart';
import 'package:dementia_care/shared/widgets/patient_detail_header.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The caregiver's patient dashboard: activity charts, settings, family,
/// alerts, notes and PIN management.
class CaregiverPatientScreen extends ConsumerWidget {
  const CaregiverPatientScreen({super.key, required this.patientId});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Patient?> patient = ref.watch(
      patientProvider(patientId),
    );
    return AppScaffold(
      title: context.l10n.caregiverTitle,
      actions: <Widget>[
        Semantics(
          button: true,
          label: context.l10n.backToPatients,
          child: IconButton(
            key: const Key('caregiver-patient-back'),
            onPressed: () => context.go('/caregiver'),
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
                    message: context.l10n.caregiverLockedNote,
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
                          ),
                          const SizedBox(height: AppMetrics.s4),
                          CareSettingsEditor(
                            settings: settings,
                            onSaved: () {},
                          ),
                          const SizedBox(height: AppMetrics.s4),
                          AlertsSection(patientId: patientId),
                          const SizedBox(height: AppMetrics.s4),
                          FamilySection(patientId: patientId),
                          const SizedBox(height: AppMetrics.s4),
                          CareNotesSection(patientId: patientId),
                          const SizedBox(height: AppMetrics.s4),
                          RecentSessionsSection(patientId: patientId),
                          const SizedBox(height: AppMetrics.s4),
                          const _PinCard(),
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

class _PinCard extends ConsumerWidget {
  const _PinCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BigCard(
      color: AppColors.bgSunken,
      child: Semantics(
        label: context.l10n.caregiverLockedNote,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.textPrimary,
                ),
                const SizedBox(width: AppMetrics.s4),
                Expanded(
                  child: Text(
                    context.l10n.caregiverLockedNote,
                    style: AppTypography.label.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppMetrics.s4),
            Align(
              alignment: Alignment.centerLeft,
              child: SecondaryButton(
                key: const Key('change-pin'),
                label: context.l10n.pinChangeButton,
                icon: Icons.password_rounded,
                semanticLabel: context.l10n.pinChangeButton,
                onPressed: () => showChangePinDialog(context, ref),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
