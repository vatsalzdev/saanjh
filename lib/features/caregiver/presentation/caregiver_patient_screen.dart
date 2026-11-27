import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/security/pin_dialogs.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/features/caregiver/presentation/widgets/alerts_section.dart';
import 'package:dementia_care/features/caregiver/presentation/widgets/care_notes_section.dart';
import 'package:dementia_care/features/dashboard/presentation/patient_activity_section.dart';
import 'package:dementia_care/features/family/presentation/family_section.dart';
import 'package:dementia_care/features/patient/application/patient_providers.dart';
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
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('caregiver-patient-back'),
          onPressed: () => context.go('/caregiver'),
          tooltip: context.l10n.backToPatients,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(context.l10n.caregiverTitle),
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
                      body: context.l10n.caregiverLockedNote,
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
                            ),
                            const SizedBox(height: 16),
                            CareSettingsEditor(
                              settings: settings,
                              onSaved: () {},
                            ),
                            const SizedBox(height: 16),
                            AlertsSection(patientId: patientId),
                            const SizedBox(height: 16),
                            FamilySection(patientId: patientId),
                            const SizedBox(height: 16),
                            CareNotesSection(patientId: patientId),
                            const SizedBox(height: 16),
                            RecentSessionsSection(patientId: patientId),
                            const SizedBox(height: 16),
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
      ),
    );
  }
}

class _PinCard extends ConsumerWidget {
  const _PinCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          const Icon(
            Icons.lock_outline_rounded,
            color: AppColors.deepBerry,
          ),
          Text(
            context.l10n.caregiverLockedNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.onSurfaceMuted,
            ),
          ),
          OutlinedButton.icon(
            key: const Key('change-pin'),
            onPressed: () => showChangePinDialog(context, ref),
            icon: const Icon(Icons.password_rounded),
            label: Text(context.l10n.pinChangeButton),
          ),
        ],
      ),
    );
  }
}
