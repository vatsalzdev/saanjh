import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/shared/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// Name, age and care team for a patient detail screen.
class PatientDetailHeader extends StatelessWidget {
  const PatientDetailHeader({super.key, required this.patient});

  final Patient patient;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String initial = patient.name.isEmpty
        ? ''
        : patient.name.substring(0, 1).toUpperCase();
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CircleAvatar(
            radius: 34,
            backgroundColor: AppColors.brightLavender,
            child: Text(
              initial,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: AppColors.deepBerry,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    patient.name,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.patientAge(patient.ageAt(DateTime.now())),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: <Widget>[
                    if (patient.primaryCaregiverName != null)
                      _TeamChip(
                        icon: Icons.volunteer_activism_outlined,
                        label: context.l10n.primaryCaregiverLabel(
                          patient.primaryCaregiverName!,
                        ),
                        color: AppColors.blushRose,
                      ),
                    if (patient.primaryDoctorName != null)
                      _TeamChip(
                        icon: Icons.medical_services_outlined,
                        label: context.l10n.primaryDoctorLabel(
                          patient.primaryDoctorName!,
                        ),
                        color: AppColors.sunshineChampagne,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamChip extends StatelessWidget {
  const _TeamChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Icon(icon, size: 18, color: AppColors.deepBerry),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.deepBerry,
            ),
          ),
        ],
      ),
    );
  }
}
