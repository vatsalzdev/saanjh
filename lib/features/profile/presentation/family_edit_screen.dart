import 'dart:io';

import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/features/family/application/family_providers.dart';
import 'package:dementia_care/features/family/presentation/family_section.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:dementia_care/shared/widgets/async_value_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The family list stays on this device. Photos are copied into app-owned
/// storage by [FamilyEditorDialog] before their path is saved.
class FamilyEditScreen extends ConsumerWidget {
  const FamilyEditScreen({required this.patientId, super.key});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      key: const Key('family-edit-screen'),
      title: context.l10n.profileFamilyTitle,
      navDestination: NavDestination.me,
      showBackButton: true,
      showProfileAction: false,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: AsyncValueView<List<FamilyMember>>(
            value: ref.watch(familyMembersProvider(patientId)),
            onRetry: () => ref.invalidate(familyMembersProvider(patientId)),
            builder: (List<FamilyMember> members) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (members.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppMetrics.space4,
                      ),
                      child: Text(
                        context.l10n.familyEmpty,
                        style: AppTypography.body.copyWith(
                          color: AppColors.ink2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  for (final FamilyMember member in members) ...<Widget>[
                    _FamilyEditRow(
                      member: member,
                      onEdit: () => _openEditor(context, ref, member),
                      onChangePhoto: () => _openEditor(
                        context,
                        ref,
                        member,
                        autoPickPhoto: true,
                      ),
                      onDelete: () => _confirmDelete(context, ref, member),
                    ),
                    const SizedBox(height: AppMetrics.s3),
                  ],
                  const SizedBox(height: AppMetrics.s2),
                  SecondaryButton(
                    key: const Key('family-add-member'),
                    label: context.l10n.addFamilyMember,
                    icon: Icons.person_add_alt_1_rounded,
                    onPressed: () => _openEditor(context, ref, null),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openEditor(
    BuildContext context,
    WidgetRef ref,
    FamilyMember? member, {
    bool autoPickPhoto = false,
  }) async {
    final FamilyMember? saved = await showDialog<FamilyMember>(
      context: context,
      builder: (BuildContext dialogContext) => FamilyEditorDialog(
        patientId: patientId,
        member: member,
        autoPickPhoto: autoPickPhoto,
      ),
    );
    if (saved == null || !context.mounted) {
      return;
    }
    try {
      await ref.read(familyRepositoryProvider).upsertFamilyMember(saved);
      ref.invalidate(familyMembersProvider(patientId));
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.familySaved)));
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.familySaveError)));
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    FamilyMember member,
  ) async {
    final bool? confirmed = await showConfirmSheet(
      context: context,
      title: context.l10n.deleteFamilyMemberTitle,
      message: context.l10n.deleteFamilyMemberBody,
      confirmLabel: context.l10n.deleteButton,
      cancelLabel: context.l10n.cancelButton,
      destructive: true,
    );
    if (confirmed != true) {
      return;
    }
    try {
      await ref
          .read(familyRepositoryProvider)
          .deleteFamilyMember(patientId, member.id);
      ref.invalidate(familyMembersProvider(patientId));
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.familyDeleted)));
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.familyDeleteError)));
      }
    }
  }
}

class _FamilyEditRow extends StatelessWidget {
  const _FamilyEditRow({
    required this.member,
    required this.onEdit,
    required this.onChangePhoto,
    required this.onDelete,
  });

  final FamilyMember member;
  final VoidCallback onEdit;
  final VoidCallback onChangePhoto;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final String? storagePath = member.photoStoragePath;
    final ImageProvider? image = storagePath != null && storagePath.isNotEmpty
        ? FileImage(File(storagePath))
        : (member.photoAssetPath != null
              ? AssetImage(member.photoAssetPath!)
              : null);
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FamilyAvatar(image: image, radius: 28, iconSize: 28),
              const SizedBox(width: AppMetrics.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(member.name, style: AppTypography.title),
                    Text(
                      relationshipName(context.l10n, member.relationship),
                      style: AppTypography.label.copyWith(color: AppColors.ink2),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: Key('family-edit-icon-${member.id}'),
                icon: const Icon(Icons.edit_rounded),
                tooltip: context.l10n.editFamilyMember,
                color: AppColors.ink,
                onPressed: onEdit,
              ),
            ],
          ),
          const SizedBox(height: AppMetrics.s3),
          Wrap(
            spacing: AppMetrics.s2,
            runSpacing: AppMetrics.s2,
            children: <Widget>[
              SecondaryButton(
                key: Key('family-change-photo-${member.id}'),
                label: context.l10n.changePhotoButton,
                icon: Icons.add_a_photo_outlined,
                onPressed: onChangePhoto,
              ),
              DestructiveButton(
                key: Key('family-delete-${member.id}'),
                label: context.l10n.deleteFamilyMember,
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
