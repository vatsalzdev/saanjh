import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/models/reminiscence_image.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final reminiscenceImagesProvider =
    StreamProvider.family<List<ReminiscenceImage>, String>(
  (ref, patientId) async* {
    try {
      yield* ref.watch(reminiscenceRepositoryProvider).watchImages(patientId);
    } on UnauthorizedDataAccessException {
      yield const <ReminiscenceImage>[];
    }
  },
);
