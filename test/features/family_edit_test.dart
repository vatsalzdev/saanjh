import 'package:dementia_care/core/media/photo_picker.dart';
import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/data/auth/authorization_provider.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/data/sample/sample_family_repository.dart';
import 'package:dementia_care/features/games/application/game_question_builder.dart';
import 'package:dementia_care/features/games/presentation/who_is_this_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

const String _managedPath =
    '/private/app/documents/family_photos/chosen.png';

class _ManagedPhotoFileService extends PhotoFileService {
  const _ManagedPhotoFileService();

  @override
  Future<bool> isManagedPhotoPath(String? candidate) async =>
      candidate == _managedPath;

  @override
  Future<void> deleteManagedPhoto(String? path) async {}
}

class _FixedPhotoPicker implements PhotoPickerService {
  const _FixedPhotoPicker(this.path);

  final String path;

  @override
  Future<String?> pickAndStore() async => path;
}

class _RecordingFamilyRepository extends SampleFamilyRepository {
  _RecordingFamilyRepository(super.data, super.auth, super.files);

  FamilyMember? saved;

  @override
  Future<void> upsertFamilyMember(FamilyMember member) async {
    saved = member;
    await super.upsertFamilyMember(member);
  }
}

void main() {
  testWidgets('family edit saves the app-owned photo path', (
    WidgetTester tester,
  ) async {
    final SampleData sample = SampleData.create();
    final FamilyMember member =
        sample.familyMembersByPatient[samplePatientMeeraId]!.first;
    final _ManagedPhotoFileService files = const _ManagedPhotoFileService();
    late final _RecordingFamilyRepository repository;

    await pumpSaanjhApp(
      tester,
      sampleOverride: sample,
      photoFileServiceOverride: files,
      photoPickerServiceOverride: const _FixedPhotoPicker(_managedPath),
      familyRepositoryBuilder: (Ref ref) {
        repository = _RecordingFamilyRepository(
          ref.watch(sampleDataProvider),
          ref.watch(dataAuthorizerProvider),
          files,
        );
        return repository;
      },
    );

    GoRouter.of(
      tester.element(find.byType(Scaffold).first),
    ).go('/profile');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('edit-family-button')));
    await tester.tap(find.byKey(const Key('edit-family-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('family-edit-screen')), findsOneWidget);
    expect(find.byKey(const Key('family-add-member')), findsOneWidget);
    expect(
      find.byKey(Key('family-change-photo-${member.id}')),
      findsOneWidget,
    );
    expect(find.byKey(Key('family-delete-${member.id}')), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(Key('family-edit-icon-${member.id}')),
    );
    await tester.tap(find.byKey(Key('family-edit-icon-${member.id}')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('family-photo-pick')));
    await tester.tap(find.byKey(const Key('family-photo-pick')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('family-consent-patient')));
    await tester.tap(find.byKey(const Key('family-consent-patient')));
    await tester.ensureVisible(
      find.byKey(const Key('family-consent-pictured')),
    );
    await tester.tap(find.byKey(const Key('family-consent-pictured')));
    await tester.ensureVisible(find.byKey(const Key('family-save')));
    await tester.tap(find.byKey(const Key('family-save')));
    await tester.pumpAndSettle();

    expect(repository.saved, isNotNull);
    expect(repository.saved!.photoStoragePath, _managedPath);
    expect(repository.saved!.photoAssetPath, isNull);
    expect(repository.saved!.consent?.isValid, isTrue);
  });

  test('Who Is This prefers a custom photo over the bundled placeholder', () {
    const String assetPath = 'assets/images/family/portrait_wife.png';
    final FamilyMember member = FamilyMember(
      id: 'member',
      patientId: 'patient',
      name: 'Sunita',
      relationship: Relationship.wife,
      photoAssetPath: assetPath,
      photoStoragePath: _managedPath,
    );

    final FamilyMember assetOnly = FamilyMember(
      id: 'asset-member',
      patientId: 'patient',
      name: 'Sunita',
      relationship: Relationship.wife,
      photoAssetPath: assetPath,
    );

    expect(GameQuestionBuilder.familyPhotoPath(member), _managedPath);
    expect(GameQuestionBuilder.familyPhotoPath(assetOnly), assetPath);
  });

  testWidgets('Who Is This requests the custom file, not the placeholder', (
    WidgetTester tester,
  ) async {
    final SampleData sample = SampleData.create();
    final List<FamilyMember> members =
        sample.familyMembersByPatient[samplePatientMeeraId]!;
    for (int index = 0; index < members.length; index += 1) {
      members[index] = members[index].copyWith(
        photoAssetPath: null,
        photoStoragePath: _managedPath,
      );
    }

    await pumpSaanjhApp(
      tester,
      sampleOverride: sample,
      photoFileServiceOverride: const _ManagedPhotoFileService(),
    );
    await openGame(tester, 'who_is_this');
    await tester.pumpAndSettle();

    expect(find.byType(WhoIsThisGame), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is Image &&
            widget.image is FileImage &&
            (widget.image as FileImage).file.path == _managedPath,
      ),
      findsWidgets,
    );
    expect(
      find.byWidgetPredicate(
        (Widget widget) => widget is Image && widget.image is AssetImage,
      ),
      findsNothing,
    );
  });

  testWidgets('a missing custom photo wires the quiet fallback', (
    WidgetTester tester,
  ) async {
    final FamilyMember member = FamilyMember(
      id: 'member',
      patientId: 'patient',
      name: 'Sunita',
      relationship: Relationship.wife,
      photoStoragePath: '/no/such/family/photo.png',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: FamilyPhoto(member: member, size: 220)),
      ),
    );

    final Finder fileImage = find.byWidgetPredicate(
      (Widget widget) => widget is Image && widget.image is FileImage,
    );
    expect(fileImage, findsOneWidget);
    expect(tester.widget<Image>(fileImage).errorBuilder, isNotNull);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: FamilyPhotoPlaceholder()),
      ),
    );
    expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);
  });
}
