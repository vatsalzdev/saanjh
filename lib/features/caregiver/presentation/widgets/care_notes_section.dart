import 'package:dementia_care/core/auth/active_actor.dart';
import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/core/utils/date_format.dart';
import 'package:dementia_care/data/models/observation.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/patient/application/patient_providers.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:dementia_care/shared/widgets/async_value_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

/// Shared free-text notes for the care team.
class CareNotesSection extends ConsumerStatefulWidget {
  const CareNotesSection({
    super.key,
    required this.patientId,
    this.readOnly = false,
  });

  final String patientId;
  final bool readOnly;

  @override
  ConsumerState<CareNotesSection> createState() => _CareNotesSectionState();
}

class _CareNotesSectionState extends ConsumerState<CareNotesSection> {
  final TextEditingController _controller = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String text = _controller.text.trim();
    if (text.isEmpty || _saving) {
      return;
    }
    final ActiveActor? actor = ref.read(activeActorProvider);
    if (actor == null || actor.role != UserRole.caregiver) {
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(observationRepositoryProvider).addObservation(
        Observation(
          id: const Uuid().v4(),
          patientId: widget.patientId,
          authorUserId: actor.userId,
          authorName: sampleCaregiverName,
          authorRole: UserRole.caregiver,
          text: text,
          createdAt: DateTime.now(),
        ),
      );
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.observationSaveError)),
      );
      return;
    }
    if (!mounted) {
      return;
    }
    _controller.clear();
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.observationSaved)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              context.l10n.observationsTitle,
              style: AppTypography.title,
            ),
          ),
          if (!widget.readOnly) ...<Widget>[
            const SizedBox(height: AppMetrics.s3),
            Semantics(
              label: context.l10n.observationHint,
              child: TextField(
                key: const Key('note-field'),
                controller: _controller,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: context.l10n.observationHint,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: AppMetrics.s3),
            Align(
              alignment: Alignment.centerLeft,
              child: PrimaryButton(
                key: const Key('note-save'),
                label: context.l10n.saveObservation,
                icon: Icons.note_add_outlined,
                onPressed: _saving ? null : _save,
              ),
            ),
          ],
          const SizedBox(height: AppMetrics.s6),
          AsyncValueView<List<Observation>>(
            value: ref.watch(patientObservationsProvider(widget.patientId)),
            onRetry: () => ref.invalidate(
              patientObservationsProvider(widget.patientId),
            ),
            builder: (List<Observation> items) {
              if (items.isEmpty) {
                return Text(
                  context.l10n.noObservations,
                  style: AppTypography.label.copyWith(
                    color: AppColors.textSecondary,
                  ),
                );
              }
              return Column(
                children: <Widget>[
                  for (final Observation observation in items)
                    Container(
                      margin: const EdgeInsets.only(bottom: AppMetrics.s3),
                      padding: const EdgeInsets.all(AppMetrics.s4),
                      decoration: BoxDecoration(
                        color: AppColors.bgBase,
                        borderRadius: BorderRadius.circular(
                          AppMetrics.inputRadius,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(observation.text, style: AppTypography.body),
                          const SizedBox(height: AppMetrics.s1),
                          Text(
                            context.l10n.observationMeta(
                              observation.authorName,
                              userRoleName(
                                context.l10n,
                                observation.authorRole,
                              ),
                              formatDate(context, observation.createdAt),
                            ),
                            style: AppTypography.label.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
