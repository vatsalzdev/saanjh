import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Copies a chosen family photo into app-owned storage and returns the local
/// path. Returns null when the person cancels the picker.
abstract interface class PhotoPickerService {
  Future<String?> pickAndStore();
}

class GalleryPhotoPicker implements PhotoPickerService {
  GalleryPhotoPicker({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> pickAndStore() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 84,
      requestFullMetadata: false,
    );
    if (picked == null) {
      return null;
    }
    final Directory documents = await getApplicationDocumentsDirectory();
    final Directory photos = Directory(p.join(documents.path, 'family_photos'));
    if (!photos.existsSync()) {
      await photos.create(recursive: true);
    }
    final String extension = p.extension(picked.path);
    final String target = p.join(
      photos.path,
      '${const Uuid().v4()}$extension',
    );
    await File(picked.path).copy(target);
    return target;
  }
}

final Provider<PhotoPickerService> photoPickerServiceProvider =
    Provider<PhotoPickerService>((Ref ref) => GalleryPhotoPicker());
