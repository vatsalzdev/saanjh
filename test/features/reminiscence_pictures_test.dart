import 'dart:io';

import 'package:dementia_care/core/media/photo_picker.dart';
import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/data/auth/authorization_provider.dart';
import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/models/reminiscence_image.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/data/sample/sample_reminiscence_repository.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
// ignore: depend_on_referenced_packages
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../helpers/pump_app.dart';

class _FixedImagePickerPlatform extends ImagePickerPlatform {
  _FixedImagePickerPlatform(this.path);

  final String path;

  @override
  Future<XFile?> getImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
  }) async => XFile(path);
}

class _FixedPathProviderPlatform extends PathProviderPlatform {
  _FixedPathProviderPlatform(this.path);

  final String path;

  @override
  Future<String?> getApplicationDocumentsPath() async => path;
}

class _TempPhotoFileService extends PhotoFileService {
  _TempPhotoFileService(this.directory);

  final Directory directory;

  @override
  Future<bool> isManagedPhotoPath(String? path) async {
    if (path == null || path.isEmpty) return false;
    final String root = p.normalize(directory.absolute.path);
    final String candidate = p.normalize(File(path).absolute.path);
    return p.isWithin(root, candidate);
  }

  @override
  Future<void> deleteManagedPhoto(String? path) async {
    if (path == null || !await isManagedPhotoPath(path)) return;
    final File file = File(path);
    if (file.existsSync()) {
      file.deleteSync();
    }
  }
}

class _FixedPhotoPicker implements PhotoPickerService {
  const _FixedPhotoPicker(this.path);

  final String? path;

  @override
  Future<String?> pickAndStore() async => path;
}

class _RecordingReminiscenceRepository extends SampleReminiscenceRepository {
  _RecordingReminiscenceRepository(super.data, super.auth, super.files);

  ReminiscenceImage? saved;
  String? deletedId;

  @override
  Future<void> saveImage(ReminiscenceImage image) async {
    saved = image;
    await super.saveImage(image);
  }

  @override
  Future<void> deleteImage(String patientId, String id) async {
    deletedId = id;
    await super.deleteImage(patientId, id);
  }
}

Directory _tempDirectory() => Directory.systemTemp.createTempSync(
      'saanjh-memory-',
    );

void main() {
  test('gallery picker copies a photo into private storage and deletes it', () async {
    final Directory root = _tempDirectory();
    addTearDown(() {
      if (root.existsSync()) {
        root.deleteSync(recursive: true);
      }
    });
    final File source = File(p.join(root.path, 'gallery.png'))
      ..writeAsBytesSync(<int>[0x89, 0x50, 0x4e, 0x47]);

    final ImagePickerPlatform previousPicker = ImagePickerPlatform.instance;
    final PathProviderPlatform previousPaths = PathProviderPlatform.instance;
    ImagePickerPlatform.instance = _FixedImagePickerPlatform(source.path);
    PathProviderPlatform.instance = _FixedPathProviderPlatform(root.path);
    addTearDown(() {
      ImagePickerPlatform.instance = previousPicker;
      PathProviderPlatform.instance = previousPaths;
    });

    final String? stored = await GalleryPhotoPicker().pickAndStore();

    expect(stored, isNotNull);
    final File copied = File(stored!);
    expect(copied.existsSync(), isTrue);
    expect(stored, contains('family_photos'));
    expect(stored, isNot(source.path));
    expect(
      p.isWithin(p.join(root.path, 'family_photos'), stored),
      isTrue,
    );

    copied.deleteSync();
    expect(copied.existsSync(), isFalse);
    expect(source.existsSync(), isTrue);
  });

  testWidgets('cancelling the picker leaves the album unchanged', (
    WidgetTester tester,
  ) async {
    final Directory root = _tempDirectory();
    addTearDown(() {
      if (root.existsSync()) {
        root.deleteSync(recursive: true);
      }
    });
    final _TempPhotoFileService files = _TempPhotoFileService(root);
    late final _RecordingReminiscenceRepository repository;

    await pumpSaanjhApp(
      tester,
      photoFileServiceOverride: files,
      reminiscenceRepositoryBuilder: (Ref ref) {
        repository = _RecordingReminiscenceRepository(
          ref.watch(sampleDataProvider),
          ref.watch(dataAuthorizerProvider),
          files,
        );
        return repository;
      },
    );
    GoRouter.of(
      tester.element(find.byType(Scaffold).first),
    ).go('/reminiscence/edit/$samplePatientMeeraId');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('reminiscence-add-picture')));
    await tester.tap(find.byKey(const Key('reminiscence-add-picture')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('reminiscence-picture-pick')));
    await tester.tap(find.byKey(const Key('reminiscence-picture-pick')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('reminiscence-caption-field')),
      'Our wedding day',
    );
    await tester.ensureVisible(find.byKey(const Key('reminiscence-save')));
    await tester.tap(find.byKey(const Key('reminiscence-save')));
    await tester.pumpAndSettle();

    expect(repository.saved, isNull);
    expect(
      find.text('Choose a picture from your gallery.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('reminiscence-edit-screen')), findsOneWidget);
  });

  testWidgets('a saved picture can be deleted with its file', (
    WidgetTester tester,
  ) async {
    final Directory root = _tempDirectory();
    addTearDown(() {
      if (root.existsSync()) {
        root.deleteSync(recursive: true);
      }
    });
    final String path = p.join(root.path, 'wedding.png');
    File(path).writeAsBytesSync(<int>[0x89, 0x50, 0x4e, 0x47]);
    final _TempPhotoFileService files = _TempPhotoFileService(root);
    late final _RecordingReminiscenceRepository repository;

    await pumpSaanjhApp(
      tester,
      photoPickerServiceOverride: _FixedPhotoPicker(path),
      photoFileServiceOverride: files,
      reminiscenceRepositoryBuilder: (Ref ref) {
        repository = _RecordingReminiscenceRepository(
          ref.watch(sampleDataProvider),
          ref.watch(dataAuthorizerProvider),
          files,
        );
        return repository;
      },
    );
    GoRouter.of(
      tester.element(find.byType(Scaffold).first),
    ).go('/reminiscence/edit/$samplePatientMeeraId');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('reminiscence-add-picture')));
    await tester.tap(find.byKey(const Key('reminiscence-add-picture')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('reminiscence-picture-pick')));
    await tester.tap(find.byKey(const Key('reminiscence-picture-pick')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('reminiscence-caption-field')),
      'Our wedding day',
    );
    await tester.ensureVisible(find.byKey(const Key('reminiscence-save')));
    await tester.tap(find.byKey(const Key('reminiscence-save')));
    await tester.pumpAndSettle();

    expect(repository.saved, isNotNull);
    expect(repository.saved!.imagePath, path);
    expect(repository.saved!.caption, 'Our wedding day');
    expect(repository.saved!.patientId, samplePatientMeeraId);
    expect(find.text('Our wedding day'), findsOneWidget);
    expect(File(path).existsSync(), isTrue);

    final String savedId = repository.saved!.id;
    await tester.ensureVisible(
      find.byKey(Key('reminiscence-delete-$savedId')),
    );
    await tester.tap(find.byKey(Key('reminiscence-delete-$savedId')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(repository.deletedId, savedId);
    expect(File(path).existsSync(), isFalse);
    expect(find.byKey(Key('reminiscence-delete-$savedId')), findsNothing);
  });

  testWidgets('a custom picture with a missing file shows the quiet fallback', (
    WidgetTester tester,
  ) async {
    final Directory root = _tempDirectory();
    addTearDown(() {
      if (root.existsSync()) {
        root.deleteSync(recursive: true);
      }
    });
    final _TempPhotoFileService files = _TempPhotoFileService(root);
    final DataAuthorizer authorizer = DataAuthorizer(
      actorLookup: () => DataActor.patient(samplePatientMeeraId),
      canAccessAssignedPatient: (String patientId, DataActor actor) async =>
          false,
    );
    final _RecordingReminiscenceRepository repository =
        _RecordingReminiscenceRepository(
      SampleData.create(),
      authorizer,
      files,
    );
    await repository.saveImage(
      ReminiscenceImage(
        id: 'deleted-photo',
        patientId: samplePatientMeeraId,
        imagePath: p.join(root.path, 'gone.png'),
        caption: 'A day we remember',
      ),
    );

    await pumpSaanjhApp(
      tester,
      photoFileServiceOverride: files,
      reminiscenceRepositoryBuilder: (Ref ref) => repository,
    );
    GoRouter.of(
      tester.element(find.byType(Scaffold).first),
    ).go('/reminiscence');
    await tester.pumpAndSettle();

    final PageView pageView = tester.widget<PageView>(
      find.byKey(const Key('reminiscence-page-view')),
    );
    pageView.controller!.jumpToPage(4);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(MemoryPhotoPlaceholder), findsWidgets);
    expect(find.text('A day we remember'), findsWidgets);
  });
}
