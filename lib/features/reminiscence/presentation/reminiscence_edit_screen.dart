import 'dart:async';
import 'dart:io';

import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/media/photo_picker.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/reminiscence_image.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/features/reminiscence/application/reminiscence_providers.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:dementia_care/shared/widgets/async_value_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

/// Personal pictures stay on this device. [PhotoPickerService] copies a gallery
/// image into app-owned storage before its path is saved here.
class ReminiscenceEditScreen extends ConsumerWidget {
  const ReminiscenceEditScreen({required this.patientId, super.key});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      key: const Key('reminiscence-edit-screen'),
      title: context.l10n.reminiscenceEditTitle,
      navDestination: NavDestination.memories,
      showBackButton: true,
      showProfileAction: false,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: AsyncValueView<List<ReminiscenceImage>>(
            value: ref.watch(reminiscenceImagesProvider(patientId)),
            onRetry: () => ref.invalidate(reminiscenceImagesProvider(patientId)),
            builder: (List<ReminiscenceImage> images) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (images.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppMetrics.space4,
                      ),
                      child: Text(
                        context.l10n.reminiscenceEmpty,
                        style: AppTypography.body.copyWith(
                          color: AppColors.ink2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  for (final ReminiscenceImage image in images) ...<Widget>[
                    _PictureRow(
                      image: image,
                      onEdit: () => _openEditor(context, ref, image),
                      onDelete: () => _confirmDelete(context, ref, image),
                    ),
                    const SizedBox(height: AppMetrics.s3),
                  ],
                  const SizedBox(height: AppMetrics.s2),
                  SecondaryButton(
                    key: const Key('reminiscence-add-picture'),
                    label: context.l10n.addReminiscencePicture,
                    icon: Icons.add_a_photo_outlined,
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
    ReminiscenceImage? image,
  ) async {
    final bool? saved = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => _PictureEditorDialog(
        patientId: patientId,
        image: image,
      ),
    );
    if (saved != true || !context.mounted) {
      return;
    }
    ref.invalidate(reminiscenceImagesProvider(patientId));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.reminiscenceSaved)));
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ReminiscenceImage image,
  ) async {
    final bool? confirmed = await showConfirmSheet(
      context: context,
      title: context.l10n.deleteReminiscenceTitle,
      message: context.l10n.deleteReminiscenceBody,
      confirmLabel: context.l10n.deleteButton,
      cancelLabel: context.l10n.cancelButton,
      destructive: true,
    );
    if (confirmed != true) {
      return;
    }
    try {
      await ref
          .read(reminiscenceRepositoryProvider)
          .deleteImage(patientId, image.id);
      ref.invalidate(reminiscenceImagesProvider(patientId));
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.reminiscenceDeleted)));
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.reminiscenceDeleteError)));
      }
    }
  }
}

class _PictureRow extends StatelessWidget {
  const _PictureRow({
    required this.image,
    required this.onEdit,
    required this.onDelete,
  });

  final ReminiscenceImage image;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppMetrics.smallRadius),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: Image.file(
                    File(image.imagePath),
                    fit: BoxFit.cover,
                    errorBuilder: (_, Object error, StackTrace? stack) =>
                        const MemoryPhotoPlaceholder(),
                  ),
                ),
              ),
              const SizedBox(width: AppMetrics.s3),
              Expanded(
                child: Text(
                  image.caption,
                  style: AppTypography.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                key: Key('reminiscence-edit-icon-${image.id}'),
                icon: const Icon(Icons.edit_rounded),
                tooltip: context.l10n.editReminiscencePicture,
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
                key: Key('reminiscence-change-photo-${image.id}'),
                label: context.l10n.reminiscenceChangePhoto,
                icon: Icons.add_a_photo_outlined,
                onPressed: onEdit,
              ),
              DestructiveButton(
                key: Key('reminiscence-delete-${image.id}'),
                label: context.l10n.deleteReminiscencePicture,
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PictureEditorDialog extends ConsumerStatefulWidget {
  const _PictureEditorDialog({required this.patientId, this.image});

  final String patientId;
  final ReminiscenceImage? image;

  @override
  ConsumerState<_PictureEditorDialog> createState() =>
      _PictureEditorDialogState();
}

class _PictureEditorDialogState extends ConsumerState<_PictureEditorDialog> {
  late final TextEditingController _caption;
  String? _imagePath;
  String? _pendingCleanupPath;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _caption = TextEditingController(text: widget.image?.caption ?? '');
    _imagePath = widget.image?.imagePath;
  }

  @override
  void dispose() {
    _caption.dispose();
    final String? pending = _pendingCleanupPath;
    if (pending != null) {
      unawaited(ref.read(photoFileServiceProvider).deleteManagedPhoto(pending));
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final String? path = await ref.read(photoPickerServiceProvider).pickAndStore();
    if (path == null || !mounted) {
      return;
    }
    final bool managed = await ref
        .read(photoFileServiceProvider)
        .isManagedPhotoPath(path);
    if (!mounted) {
      return;
    }
    if (!managed) {
      setState(() => _error = context.l10n.reminiscencePhotoError);
      return;
    }
    setState(() {
      final String? previous = _pendingCleanupPath;
      if (previous != null && previous != path) {
        unawaited(ref.read(photoFileServiceProvider).deleteManagedPhoto(previous));
      }
      _pendingCleanupPath = path;
      _imagePath = path;
      _error = null;
    });
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    final String caption = _caption.text.trim();
    if (caption.isEmpty || _imagePath == null) {
      setState(() {
        _error = caption.isEmpty
            ? context.l10n.reminiscenceCaptionRequired
            : context.l10n.reminiscencePhotoError;
      });
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(reminiscenceRepositoryProvider).saveImage(
            ReminiscenceImage(
              id: widget.image?.id ?? const Uuid().v4(),
              patientId: widget.patientId,
              imagePath: _imagePath!,
              caption: caption,
            ),
          );
      _pendingCleanupPath = null;
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on Object {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = context.l10n.reminiscenceSaveError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: AppMetrics.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                widget.image == null
                    ? context.l10n.addReminiscencePicture
                    : context.l10n.editReminiscencePicture,
                style: AppTypography.title,
              ),
              const SizedBox(height: AppMetrics.s4),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
                child: SizedBox(
                  height: 180,
                  child: _imagePath == null
                      ? const MemoryPhotoPlaceholder()
                      : Image.file(
                          File(_imagePath!),
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, Object error, StackTrace? stack) =>
                              const MemoryPhotoPlaceholder(),
                        ),
                ),
              ),
              const SizedBox(height: AppMetrics.s4),
              SecondaryButton(
                key: const Key('reminiscence-picture-pick'),
                label: _imagePath == null
                    ? context.l10n.reminiscencePickPhoto
                    : context.l10n.reminiscenceChangePhoto,
                icon: Icons.add_a_photo_outlined,
                onPressed: _saving ? null : _pickPhoto,
              ),
              const SizedBox(height: AppMetrics.s4),
              Text(context.l10n.reminiscenceCaptionLabel, style: AppTypography.label),
              const SizedBox(height: AppMetrics.s2),
              TextField(
                key: const Key('reminiscence-caption-field'),
                controller: _caption,
                maxLength: 60,
                style: AppTypography.body,
                decoration: InputDecoration(
                  hintText: context.l10n.reminiscenceCaptionHint,
                  counterText: '',
                ),
              ),
              if (_error != null) ...<Widget>[
                const SizedBox(height: AppMetrics.s3),
                Text(
                  _error!,
                  style: AppTypography.label.copyWith(color: AppColors.danger),
                ),
              ],
              const SizedBox(height: AppMetrics.s6),
              PrimaryButton(
                key: const Key('reminiscence-save'),
                label: context.l10n.reminiscenceSave,
                icon: Icons.check_rounded,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
