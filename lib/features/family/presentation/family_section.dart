import 'dart:io';

import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/media/photo_picker.dart';
import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/core/utils/date_format.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/photo_consent.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/data/models/reminiscence_image.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/family/application/family_providers.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

/// The caregiver's family list. Photos are always paired with recorded consent.
class FamilySection extends ConsumerWidget {
  const FamilySection({super.key, required this.patientId});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<FamilyMember>> members = ref.watch(
      familyMembersProvider(patientId),
    );
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  context.l10n.familySectionTitle,
                  style: AppTypography.title,
                ),
              ),
              SecondaryButton(
                key: const Key('family-add'),
                label: context.l10n.addFamilyMember,
                icon: Icons.person_add_alt_1_rounded,
                onPressed: () => _openEditor(context, ref, null),
              ),
            ],
          ),
          const SizedBox(height: 12),
          members.when(
            data: (List<FamilyMember> items) {
              if (items.isEmpty) {
                return Text(
                  context.l10n.familyEmpty,
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondary,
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
              style: AppTypography.body,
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
          FamilyEditorDialog(patientId: patientId, member: member),
    );
    if (saved == null || !context.mounted) {
      return;
    }
    try {
      await ref.read(familyRepositoryProvider).upsertFamilyMember(saved);
    } on Object {
      // A save can commit before old-photo cleanup throws; orphan cleanup keeps
      // the newly saved photo because it is still referenced by the member.
      try {
        final List<ReminiscenceImage> memories = await ref
            .read(reminiscenceRepositoryProvider)
            .getImages(patientId);
        await ref.read(familyRepositoryProvider).cleanupOrphanedPhotos(
          referencedPaths: <String>{
            for (final ReminiscenceImage image in memories) image.imagePath,
          },
        );
      } on Object {
        // Best-effort cleanup; the save error below is what the user needs.
      }
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.familySaveError)));
      }
      return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.familySaved)));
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
          SecondaryButton(
            label: context.l10n.cancelButton,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          PrimaryButton(
            key: const Key('family-delete-confirm'),
            label: context.l10n.deleteButton,
            onPressed: () => Navigator.of(dialogContext).pop(true),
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
      await ref
          .read(photoFileServiceProvider)
          .deleteManagedPhoto(member.photoStoragePath);
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.familyDeleteError)));
      }
      return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.familyDeleted)));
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
    final ImageProvider? image = member.photoStoragePath != null
        ? FileImage(File(member.photoStoragePath!))
        : (member.photoAssetPath != null
              ? AssetImage(member.photoAssetPath!)
              : null);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgBase,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          FamilyAvatar(image: image, radius: 26, iconSize: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(member.name, style: AppTypography.label),
                const SizedBox(height: 2),
                Text(
                  relationshipName(context.l10n, member.relationship),
                  style: AppTypography.label.copyWith(
                    color: AppColors.textSecondary,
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
                          ? AppColors.accent100
                          : AppColors.bgSunken,
                    ),
                    if (member.consent != null)
                      _Tag(
                        label: context.l10n.photoConsentRecorded(
                          formatDate(context, member.consent!.recordedAt),
                          member.consent!.recordedByName,
                        ),
                        color: AppColors.bgSunken,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    SecondaryButton(
                      key: Key('family-edit-${member.id}'),
                      label: context.l10n.editFamilyMember,
                      icon: Icons.edit_outlined,
                      onPressed: onEdit,
                    ),
                    SecondaryButton(
                      key: Key('family-delete-${member.id}'),
                      label: context.l10n.deleteFamilyMember,
                      icon: Icons.delete_outline_rounded,
                      onPressed: onDelete,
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Text(
        label,
        style: AppTypography.label.copyWith(color: AppColors.textPrimary),
      ),
    );
  }
}

class FamilyEditorDialog extends ConsumerStatefulWidget {
  const FamilyEditorDialog({
    required this.patientId,
    this.member,
    this.autoPickPhoto = false,
    super.key,
  });

  final String patientId;
  final FamilyMember? member;
  final bool autoPickPhoto;

  @override
  ConsumerState<FamilyEditorDialog> createState() => _FamilyEditorDialogState();
}

class _FamilyEditorDialogState extends ConsumerState<FamilyEditorDialog> {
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
  late final PhotoFileService _photoFiles;
  final Set<String> _pendingCleanupPaths = <String>{};

  bool get _hasPhoto => _storagePath != null || _assetPath != null;

  bool get _consentComplete => _patientConfirmed && _picturedConfirmed;

  @override
  void initState() {
    super.initState();
    _photoFiles = ref.read(photoFileServiceProvider);
    if (widget.autoPickPhoto) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _pickPhoto());
    }
  }

  @override
  void dispose() {
    if (_pendingCleanupPaths.isNotEmpty) {
      final String? savedPath = _storagePath;
      for (final String path in _pendingCleanupPaths) {
        if (path != savedPath) {
          // Best-effort; do not block dispose.
          _photoFiles.deleteManagedPhoto(path);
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.photoSaveError)));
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
          SecondaryButton(
            label: l10n.cancelButton,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          PrimaryButton(
            key: const Key('family-consent-withdraw-confirm'),
            label: l10n.consentWithdrawConfirm,
            onPressed: () => Navigator.of(dialogContext).pop(true),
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
    final AppLocalizations l10n = context.l10n;
    final ImageProvider? image = _storagePath != null
        ? FileImage(File(_storagePath!))
        : (_assetPath != null ? AssetImage(_assetPath!) : null);
    return AlertDialog(
      title: Text(
        widget.member == null ? l10n.addFamilyMember : l10n.familyEditTitle,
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
                      child: Text(relationshipName(l10n, relationship)),
                    ),
                ],
                onChanged: (Relationship? value) {
                  if (value != null) {
                    setState(() => _relationship = value);
                  }
                },
              ),
              const SizedBox(height: 18),
              Text(l10n.familyPhotoLabel, style: AppTypography.label),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  FamilyAvatar(image: image, radius: 34, iconSize: 32),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: <Widget>[
                        SecondaryButton(
                          key: const Key('family-photo-pick'),
                          label: _hasPhoto
                              ? l10n.changePhotoButton
                              : l10n.addPhotoButton,
                          icon: Icons.add_a_photo_outlined,
                          onPressed: _saving ? null : _pickPhoto,
                        ),
                        if (_hasPhoto)
                          SecondaryButton(
                            key: const Key('family-photo-remove'),
                            label: l10n.removePhotoButton,
                            icon: Icons.hide_image_outlined,
                            onPressed: _saving ? null : _removePhoto,
                          ),
                        if (_hasPhoto && widget.member?.canShowPhoto == true)
                          SecondaryButton(
                            key: const Key('family-consent-withdraw'),
                            label: l10n.consentWithdrawButton,
                            icon: Icons.privacy_tip_outlined,
                            onPressed: _saving ? null : _withdrawConsent,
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
                  style: AppTypography.label.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                CheckboxListTile(
                  key: const Key('family-consent-patient'),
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
                  key: const Key('family-consent-pictured'),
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
                  style: AppTypography.label.copyWith(
                    color: AppColors.danger500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: <Widget>[
        SecondaryButton(
          label: l10n.cancelButton,
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
        ),
        PrimaryButton(
          key: const Key('family-save'),
          label: l10n.saveFamilyMember,
          onPressed: _saving ? null : _save,
        ),
      ],
    );
  }
}

/// A family photo that falls back to a quiet silhouette if its file is gone.
class FamilyAvatar extends StatelessWidget {
  const FamilyAvatar({
    required this.image,
    required this.radius,
    required this.iconSize,
    super.key,
  });

  final ImageProvider? image;
  final double radius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Icon(
      Icons.person_outline_rounded,
      size: iconSize,
      color: AppColors.textPrimary,
    );
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.supportLavender,
      child: ClipOval(
        child: image == null
            ? fallback
            : Image(
                image: image!,
                fit: BoxFit.cover,
                width: radius * 2,
                height: radius * 2,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
