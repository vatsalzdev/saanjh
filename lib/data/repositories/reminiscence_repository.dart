import 'package:dementia_care/data/models/reminiscence_image.dart';

abstract interface class ReminiscenceRepository {
  Future<List<ReminiscenceImage>> getImages(String patientId);

  Stream<List<ReminiscenceImage>> watchImages(String patientId);

  Future<void> saveImage(ReminiscenceImage image);

  Future<void> deleteImage(String patientId, String id);
}
