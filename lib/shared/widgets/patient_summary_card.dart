import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/core/utils/date_format.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/features/family/application/family_providers.dart';
import 'package:dementia_care/features/patient/application/patient_providers.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A read-only patient summary used by the caregiver and doctor dashboards.
class PatientSummaryCard extends ConsumerWidget {
  const PatientSummaryCard({
    super.key,
    required this.patient,
    this.onTap,
  });

  final Patient patient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<FamilyMember>> family = ref.watch(
      familyMembersProvider(patient.id),
    );
    final AsyncValue<GameSession?> lastSession = ref.watch(
      lastSessionProvider(patient.id),
    );
    final String initial = patient.name.isEmpty
        ? ''
        : patient.name.substring(0, 1).toUpperCase();
    final String age = context.l10n.patientAge(patient.ageAt(DateTime.now()));

    return BigCard(
      onTap: onTap,
      semanticLabel: '${patient.name}. $age',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CircleAvatar(
                radius: AppMetrics.s8,
                backgroundColor: AppColors.supportLavender,
                child: Text(
                  initial,
                  style: AppTypography.title.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppMetrics.s4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(patient.name, style: AppTypography.title),
                    const SizedBox(height: AppMetrics.s1),
                    Text(
                      age,
                      style: AppTypography.label.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.primary500,
                ),
            ],
          ),
          const SizedBox(height: AppMetrics.s4),
          Wrap(
            spacing: AppMetrics.s3,
            runSpacing: AppMetrics.s2,
            children: <Widget>[
              family.when(
                data: (List<FamilyMember> members) {
                  final int active = members
                      .where((FamilyMember member) => member.isActive)
                      .length;
                  return _InfoChip(
                    icon: Icons.groups_outlined,
                    label: context.l10n.familyMemberCount(active),
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (Object error, StackTrace stackTrace) =>
                    const SizedBox.shrink(),
              ),
              lastSession.when(
                data: (GameSession? session) {
                  if (session == null) {
                    return _InfoChip(
                      icon: Icons.schedule_outlined,
                      label: context.l10n.noActivityYet,
                    );
                  }
                  return _InfoChip(
                    icon: Icons.schedule_outlined,
                    label: context.l10n.lastActivityLabel(
                      formatDate(context, session.startTime),
                    ),
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (Object error, StackTrace stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppMetrics.s3,
        vertical: AppMetrics.s2,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgBase,
        borderRadius: BorderRadius.circular(AppMetrics.pillRadius),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppMetrics.s2,
        runSpacing: AppMetrics.s1,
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
