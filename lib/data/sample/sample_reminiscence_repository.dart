import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/models/reminiscence_image.dart';
import 'package:dementia_care/data/repositories/reminiscence_repository.dart';
import 'package:dementia_care/data/sample/sample_data.dart';

class SampleReminiscenceRepository implements ReminiscenceRepository {
  SampleReminiscenceRepository(SampleData _, this._auth, this._files)
    : _imagesByPatient = <String, List<ReminiscenceImage>>{};

  final Map<String, List<ReminiscenceImage>> _imagesByPatient;
  final DataAuthorizer _auth;
  final PhotoFileService _files;

  @override
  Future<List<ReminiscenceImage>> getImages(String patientId) async {
    await _auth.requirePatientAccess(patientId);
    return List<ReminiscenceImage>.of(
      _imagesByPatient[patientId] ?? const <ReminiscenceImage>[],
    );
  }

  @override
  Stream<List<ReminiscenceImage>> watchImages(String patientId) async* {
    yield await getImages(patientId);
  }

  @override
  Future<void> saveImage(ReminiscenceImage image) async {
    await _auth.requirePatientAccess(image.patientId, write: true);
    if (!await _files.isManagedPhotoPath(image.imagePath)) {
      throw ArgumentError('Image must be stored in app-managed storage.');
    }
    final List<ReminiscenceImage> images = _imagesByPatient.putIfAbsent(
      image.patientId,
      () => <ReminiscenceImage>[],
    );
    final int index = images.indexWhere(
      (ReminiscenceImage existing) => existing.id == image.id,
    );
    if (index >= 0) {
      final String previousPath = images[index].imagePath;
      images[index] = image;
      if (previousPath != image.imagePath) {
        await _files.deleteManagedPhoto(previousPath);
      }
    } else {
      images.add(image);
    }
  }

  @override
  Future<void> deleteImage(String patientId, String id) async {
    await _auth.requirePatientAccess(patientId, write: true);
    final List<ReminiscenceImage> images =
        _imagesByPatient[patientId] ?? const <ReminiscenceImage>[];
    ReminiscenceImage? existing;
    for (final ReminiscenceImage image in images) {
      if (image.id == id) {
        existing = image;
        break;
      }
    }
    _imagesByPatient[patientId]?.removeWhere(
      (ReminiscenceImage image) => image.id == id,
    );
    if (existing != null) {
      await _files.deleteManagedPhoto(existing.imagePath);
    }
  }
}
