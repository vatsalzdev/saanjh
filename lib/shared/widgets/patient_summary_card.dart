import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/utils/date_format.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/features/family/application/family_providers.dart';
import 'package:dementia_care/features/patient/application/patient_providers.dart';
import 'package:dementia_care/shared/widgets/app_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A read-only patient summary used by the caregiver and doctor previews.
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
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<FamilyMember>> family = ref.watch(
      familyMembersProvider(patient.id),
    );
    final AsyncValue<GameSession?> lastSession = ref.watch(
      lastSessionProvider(patient.id),
    );
    final String initial = patient.name.isEmpty
        ? ''
        : patient.name.substring(0, 1).toUpperCase();

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.brightLavender,
                child: Text(
                  initial,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppColors.deepBerry,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(patient.name, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.patientAge(
                        patient.ageAt(DateTime.now()),
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.royalPlum,
                ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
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
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.brightIvory,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        runSpacing: 4,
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
