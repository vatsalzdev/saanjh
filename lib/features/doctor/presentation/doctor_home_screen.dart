import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/features/doctor/application/doctor_providers.dart';
import 'package:dementia_care/shared/widgets/async_value_view.dart';
import 'package:dementia_care/shared/widgets/demo_data_banner.dart';
import 'package:dementia_care/shared/widgets/patient_summary_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Phase 0 preview of the doctor area. Only assigned patients are shown.
class DoctorHomeScreen extends ConsumerWidget {
  const DoctorHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<Patient>> patients = ref.watch(doctorPatientsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('doctor-back'),
          onPressed: () {
            ref.read(sessionControllerProvider.notifier).signOut();
            context.go('/');
          },
          tooltip: context.l10n.backToWelcome,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(context.l10n.doctorTitle),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 940),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const DemoDataBanner(),
                  const SizedBox(height: 26),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        context.l10n.doctorPatientsTitle,
                        style: theme.textTheme.headlineSmall,
                      ),
                      patients.when(
                        data: (List<Patient> items) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.sunshineChampagne,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            context.l10n.assignedPatientCount(items.length),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.deepBerry,
                            ),
                          ),
                        ),
                        loading: () => const SizedBox.shrink(),
                        error: (Object error, StackTrace stackTrace) =>
                            const SizedBox.shrink(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AsyncValueView<List<Patient>>(
                    value: patients,
                    onRetry: () => ref.invalidate(doctorPatientsProvider),
                    builder: (List<Patient> items) {
                      if (items.isEmpty) {
                        return EmptyStateView(
                          title: context.l10n.noDataYet,
                          body: context.l10n.errorGeneric,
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
                            const SizedBox(height: 14),
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    context.l10n.doctorPreviewNote,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
