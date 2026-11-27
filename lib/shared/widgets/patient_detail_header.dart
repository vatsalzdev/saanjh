import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:material_ui/material_ui.dart';

/// Name, age and care team for a patient detail screen.
class PatientDetailHeader extends StatelessWidget {
  const PatientDetailHeader({super.key, required this.patient});

  final Patient patient;

  @override
  Widget build(BuildContext context) {
    final String initial = patient.name.isEmpty
        ? ''
        : patient.name.substring(0, 1).toUpperCase();
    return BigCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CircleAvatar(
            radius: AppMetrics.s8,
            backgroundColor: AppColors.supportLavender,
            child: Text(
              initial,
              style: AppTypography.heading.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: AppMetrics.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(patient.name, style: AppTypography.heading),
                ),
                const SizedBox(height: AppMetrics.s1),
                Text(
                  context.l10n.patientAge(patient.ageAt(DateTime.now())),
                  style: AppTypography.label.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppMetrics.s3),
                Wrap(
                  spacing: AppMetrics.s2,
                  runSpacing: AppMetrics.s2,
                  children: <Widget>[
                    if (patient.primaryCaregiverName != null)
                      _TeamChip(
                        icon: Icons.volunteer_activism_outlined,
                        label: context.l10n.primaryCaregiverLabel(
                          patient.primaryCaregiverName!,
                        ),
                        color: AppColors.primary100,
                      ),
                    if (patient.primaryDoctorName != null)
                      _TeamChip(
                        icon: Icons.medical_services_outlined,
                        label: context.l10n.primaryDoctorLabel(
                          patient.primaryDoctorName!,
                        ),
                        color: AppColors.accent100,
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
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppMetrics.s3,
        vertical: AppMetrics.s2,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppMetrics.pillRadius),
      ),
      child: Wrap(
        spacing: AppMetrics.s2,
        runSpacing: AppMetrics.s1,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Icon(icon, size: 18, color: AppColors.textPrimary),
          Text(
            label,
            style: AppTypography.label.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
