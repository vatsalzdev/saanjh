import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Manages family photo files stored in app-owned local storage.
///
/// Photo paths are local-only and must not be logged. Files are kept inside the
/// app documents `family_photos` directory.
class PhotoFileService {
  const PhotoFileService();

  Future<Directory> _photosDirectory() async {
    final Directory documents = await getApplicationDocumentsDirectory();
    return Directory(p.join(documents.path, 'family_photos'));
  }

  Future<bool> isManagedPhotoPath(String? path) async {
    if (path == null || path.isEmpty) return false;
    final Directory dir = await _photosDirectory();
    final String normalizedDir = p.normalize(dir.absolute.path);
    final String normalizedPath = p.normalize(File(path).absolute.path);
    return p.isWithin(normalizedDir, normalizedPath) ||
        normalizedPath == normalizedDir;
  }

  Future<void> deleteManagedPhoto(String? path) async {
    if (path == null || path.isEmpty) return;
    final bool managed = await isManagedPhotoPath(path);
    if (!managed) return;
    final File file = File(path);
    if (!await file.exists()) return;
    try {
      await file.delete();
    } on FileSystemException {
      // Best-effort cleanup; callers should not expose raw paths/errors.
    }
  }

  /// Deletes app-managed photo files that are no longer referenced.
  /// Only files inside the app `family_photos` directory are considered.
  Future<int> cleanupOrphanedPhotos(
    Set<String> referencedPaths, {
    Directory? directory,
  }) async {
    final Directory dir = directory ?? await _photosDirectory();
    if (!await dir.exists()) return 0;
    final String normalizedDir = p.normalize(dir.absolute.path);
    final Set<String> referenced = <String>{
      for (final String path in referencedPaths)
        if (path.isNotEmpty) p.normalize(File(path).absolute.path),
    };
    int deleted = 0;
    await for (final FileSystemEntity entity in dir.list(followLinks: false)) {
      if (entity is! File) continue;
      final String normalizedPath = p.normalize(entity.absolute.path);
      if (!p.isWithin(normalizedDir, normalizedPath)) continue;
      if (referenced.contains(normalizedPath)) continue;
      try {
        await entity.delete();
        deleted++;
      } on FileSystemException {
        // Best-effort cleanup.
      }
    }
    return deleted;
  }
}
