import 'dart:io';

import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/media/photo_picker.dart';
import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/utils/date_format.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/photo_consent.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/family/application/family_providers.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:dementia_care/shared/widgets/app_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

/// The caregiver's family list. Photos are always paired with recorded consent.
class FamilySection extends ConsumerWidget {
  const FamilySection({super.key, required this.patientId});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<FamilyMember>> members = ref.watch(
      familyMembersProvider(patientId),
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                context.l10n.familySectionTitle,
                style: theme.textTheme.titleLarge,
              ),
              OutlinedButton.icon(
                key: const Key('family-add'),
                onPressed: () => _openEditor(context, ref, null),
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: Text(context.l10n.addFamilyMember),
              ),
            ],
          ),
          const SizedBox(height: 12),
          members.when(
            data: (List<FamilyMember> items) {
              if (items.isEmpty) {
                return Text(
                  context.l10n.familyEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                );
              }
              return Column(
                children: <Widget>[
                  for (final FamilyMember member in items)
                    _MemberRow(
                      member: member,
                      onEdit: () => _openEditor(context, ref, member),
                      onDelete: () => _confirmDelete(context, ref, member),
                    ),
                ],
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (Object error, StackTrace stackTrace) => Text(
              context.l10n.errorGeneric,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openEditor(
    BuildContext context,
    WidgetRef ref,
    FamilyMember? member,
  ) async {
    final FamilyMember? saved = await showDialog<FamilyMember>(
      context: context,
      builder: (BuildContext dialogContext) =>
          _FamilyEditorDialog(patientId: patientId, member: member),
    );
    if (saved == null || !context.mounted) {
      return;
    }
    final String? previous = member?.photoStoragePath;
    final String? next = saved.photoStoragePath;
    try {
      await ref.read(familyRepositoryProvider).upsertFamilyMember(saved);
      final PhotoFileService files = ref.read(photoFileServiceProvider);
      if (previous != null && previous != next) {
        await files.deleteManagedPhoto(previous);
      }
    } on Object {
      // If save failed, avoid leaving a newly picked file orphaned.
      if (next != null && next != previous) {
        await ref.read(photoFileServiceProvider).deleteManagedPhoto(next);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.familySaveError)),
        );
      }
      return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.familySaved)),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    FamilyMember member,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(context.l10n.deleteFamilyMemberTitle),
        content: Text(context.l10n.deleteFamilyMemberBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.cancelButton),
          ),
          FilledButton(
            key: const Key('family-delete-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.deleteButton),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    try {
      await ref
          .read(familyRepositoryProvider)
          .deleteFamilyMember(patientId, member.id);
      await ref.read(photoFileServiceProvider).deleteManagedPhoto(member.photoStoragePath);
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.familyDeleteError)),
        );
      }
      return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.familyDeleted)),
      );
    }
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.onEdit,
    required this.onDelete,
  });

  final FamilyMember member;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ImageProvider? image = member.photoStoragePath != null
        ? FileImage(File(member.photoStoragePath!))
        : (member.photoAssetPath != null
              ? AssetImage(member.photoAssetPath!)
              : null);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.brightIvory,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.brightLavender,
            backgroundImage: image,
            child: image == null
                ? const Icon(Icons.person_outline_rounded)
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(member.name, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  relationshipName(context.l10n, member.relationship),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: <Widget>[
                    _Tag(
                      label: member.isActive
                          ? context.l10n.activeFamilyMember
                          : context.l10n.hiddenFamilyMember,
                      color: member.isActive
                          ? AppColors.sunshineChampagne
                          : AppColors.surfaceHigh,
                    ),
                    if (member.consent != null)
                      _Tag(
                        label: context.l10n.photoConsentRecorded(
                          formatDate(context, member.consent!.recordedAt),
                          member.consent!.recordedByName,
                        ),
                        color: AppColors.surfaceLow,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    TextButton.icon(
                      key: Key('family-edit-${member.id}'),
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(context.l10n.editFamilyMember),
                    ),
                    TextButton.icon(
                      key: Key('family-delete-${member.id}'),
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: Text(context.l10n.deleteFamilyMember),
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

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: AppColors.deepBerry,
        ),
      ),
    );
  }
}

class _FamilyEditorDialog extends ConsumerStatefulWidget {
  const _FamilyEditorDialog({required this.patientId, this.member});

  final String patientId;
  final FamilyMember? member;

  @override
  ConsumerState<_FamilyEditorDialog> createState() =>
      _FamilyEditorDialogState();
}

class _FamilyEditorDialogState extends ConsumerState<_FamilyEditorDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.member?.name ?? '',
  );
  late Relationship _relationship =
      widget.member?.relationship ?? Relationship.other;
  late String? _storagePath = widget.member?.photoStoragePath;
  late String? _assetPath = widget.member?.photoAssetPath;
  late bool _patientConfirmed = widget.member?.consent?.isValid ?? false;
  late bool _picturedConfirmed = widget.member?.consent?.isValid ?? false;
  bool _saving = false;
  String? _error;
  final Set<String> _pendingCleanupPaths = <String>{};

  bool get _hasPhoto => _storagePath != null || _assetPath != null;

  bool get _consentComplete => _patientConfirmed && _picturedConfirmed;

  @override
  void dispose() {
    if (_pendingCleanupPaths.isNotEmpty) {
      final PhotoFileService files = ref.read(photoFileServiceProvider);
      final String? savedPath = _storagePath;
      for (final String path in _pendingCleanupPaths) {
        if (path != savedPath) {
          // Best-effort; do not block dispose.
          files.deleteManagedPhoto(path);
        }
      }
    }
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final String? previous = _storagePath;
    try {
      final String? path = await ref
          .read(photoPickerServiceProvider)
          .pickAndStore();
      if (path == null || !mounted) {
        return;
      }
      setState(() {
        _storagePath = path;
        _assetPath = null;
        _patientConfirmed = false;
        _picturedConfirmed = false;
        _error = null;
        _pendingCleanupPaths.add(path);
      });
      // Do not delete previous managed file until save succeeds; keep it so
      // cancel/failure cannot lose the original photo.
      if (previous != null && previous != path) {
        _pendingCleanupPaths.add(previous);
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.photoSaveError)),
        );
      }
    }
  }

  Future<void> _removePhoto() async {
    setState(() {
      _storagePath = null;
      _assetPath = null;
      _patientConfirmed = false;
      _picturedConfirmed = false;
      _error = null;
    });
  }

  Future<void> _withdrawConsent() async {
    final l10n = context.l10n;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.consentWithdrawTitle),
        content: Text(l10n.consentWithdrawBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            key: const Key('family-consent-withdraw-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.consentWithdrawConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _storagePath = null;
      _assetPath = null;
      _patientConfirmed = false;
      _picturedConfirmed = false;
      _error = null;
    });
  }

  Future<void> _save() async {
    final String name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = context.l10n.familyNameRequired);
      return;
    }
    if (_hasPhoto && !_consentComplete) {
      setState(() => _error = context.l10n.consentRequired);
      return;
    }
    setState(() => _saving = true);
    final PhotoConsent? consent;
    if (!_hasPhoto) {
      consent = null;
    } else {
      final FamilyMember? existing = widget.member;
      final bool samePhoto =
          existing?.photoStoragePath == _storagePath &&
          existing?.photoAssetPath == _assetPath;
      if (samePhoto && existing?.consent?.isValid == true) {
        consent = existing!.consent;
      } else {
        consent = PhotoConsent(
          recordedAt: DateTime.now(),
          recordedByName: sampleCaregiverName,
          patientOrGuardianConfirmed: _patientConfirmed,
          personPicturedConfirmed: _picturedConfirmed,
        );
      }
    }
    final FamilyMember result = FamilyMember(
      id: widget.member?.id ?? const Uuid().v4(),
      patientId: widget.patientId,
      name: name,
      relationship: _relationship,
      photoAssetPath: _assetPath,
      photoStoragePath: _storagePath,
      isActive: widget.member?.isActive ?? true,
      consent: consent,
    );
    // Keep only paths not referenced by saved state for post-save cleanup.
    _pendingCleanupPaths.remove(result.photoStoragePath);
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    final ImageProvider? image = _storagePath != null
        ? FileImage(File(_storagePath!))
        : (_assetPath != null ? AssetImage(_assetPath!) : null);
    return AlertDialog(
      title: Text(
        widget.member == null
            ? l10n.addFamilyMember
            : l10n.familyEditTitle,
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextField(
                key: const Key('family-name-field'),
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.familyNameLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Relationship>(
                initialValue: _relationship,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.familyRelationshipLabel,
                  border: const OutlineInputBorder(),
                ),
                items: <DropdownMenuItem<Relationship>>[
                  for (final Relationship relationship in Relationship.values)
                    DropdownMenuItem<Relationship>(
                      value: relationship,
                      child: Text(
                        relationshipName(l10n, relationship),
                      ),
                    ),
                ],
                onChanged: (Relationship? value) {
                  if (value != null) {
                    setState(() => _relationship = value);
                  }
                },
              ),
              const SizedBox(height: 18),
              Text(l10n.familyPhotoLabel, style: theme.textTheme.titleSmall),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: AppColors.brightLavender,
                    backgroundImage: image,
                    child: image == null
                        ? const Icon(Icons.person_outline_rounded, size: 32)
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: <Widget>[
                        OutlinedButton.icon(
                          key: const Key('family-photo-pick'),
                          onPressed: _saving ? null : _pickPhoto,
                          icon: const Icon(Icons.add_a_photo_outlined),
                          label: Text(
                            _hasPhoto
                                ? l10n.changePhotoButton
                                : l10n.addPhotoButton,
                          ),
                        ),
                        if (_hasPhoto)
                          TextButton.icon(
                            key: const Key('family-photo-remove'),
                            onPressed: _saving ? null : _removePhoto,
                            icon: const Icon(Icons.hide_image_outlined),
                            label: Text(l10n.removePhotoButton),
                          ),
                        if (_hasPhoto && widget.member?.canShowPhoto == true)
                          TextButton.icon(
                            key: const Key('family-consent-withdraw'),
                            onPressed: _saving ? null : _withdrawConsent,
                            icon: const Icon(Icons.privacy_tip_outlined),
                            label: Text(l10n.consentWithdrawButton),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_hasPhoto) ...<Widget>[
                const SizedBox(height: 12),
                Text(
                  l10n.photoOptionalNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _patientConfirmed,
                  onChanged: _saving
                      ? null
                      : (bool? value) {
                          setState(() {
                            _patientConfirmed = value ?? false;
                            _error = null;
                          });
                        },
                  title: Text(l10n.consentPatientCheckbox),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _picturedConfirmed,
                  onChanged: _saving
                      ? null
                      : (bool? value) {
                          setState(() {
                            _picturedConfirmed = value ?? false;
                            _error = null;
                          });
                        },
                  title: Text(l10n.consentPicturedCheckbox),
                ),
              ],
              if (_error != null) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          key: const Key('family-save'),
          onPressed: _saving ? null : _save,
          child: Text(l10n.saveFamilyMember),
        ),
      ],
    );
  }
}
