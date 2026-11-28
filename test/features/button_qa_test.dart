import 'package:dementia_care/core/media/photo_picker.dart';
import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/data/auth/authorization_provider.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/data/sample/sample_family_repository.dart';
import 'package:dementia_care/features/profile/presentation/family_edit_screen.dart';
import 'package:dementia_care/features/profile/presentation/onboarding_screen.dart';
import 'package:dementia_care/features/profile/presentation/profile_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

const String _managedPath = '/private/app/documents/family_photos/qa.png';

class _CountingPhotoPicker implements PhotoPickerService {
  _CountingPhotoPicker();

  int calls = 0;

  @override
  Future<String?> pickAndStore() async {
    calls += 1;
    return _managedPath;
  }
}

class _ManagedPhotoFileService extends PhotoFileService {
  const _ManagedPhotoFileService();

  @override
  Future<bool> isManagedPhotoPath(String? candidate) async =>
      candidate == _managedPath;

  @override
  Future<void> deleteManagedPhoto(String? path) async {}
}

class _RecordingFamilyRepository extends SampleFamilyRepository {
  _RecordingFamilyRepository(super.data, super.auth, super.files);

  FamilyMember? saved;
  String? deletedId;

  @override
  Future<void> upsertFamilyMember(FamilyMember member) async {
    saved = member;
    await super.upsertFamilyMember(member);
  }

  @override
  Future<void> deleteFamilyMember(String patientId, String memberId) async {
    deletedId = memberId;
    await super.deleteFamilyMember(patientId, memberId);
  }
}

Future<void> _goTo(WidgetTester tester, String path) async {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the custom back button is tappable and returns home', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    await _goTo(tester, '/profile');

    final Finder back = find.byKey(const Key('app-back-button'));
    expect(back, findsOneWidget);
    final Container button = tester.widget<Container>(back);
    final BoxDecoration decoration = button.decoration! as BoxDecoration;
    expect(decoration.shape, BoxShape.circle);
    expect(decoration.color, AppColors.surface);
    expect(decoration.boxShadow, isNotEmpty);
    expect(tester.getSize(back).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(back).height, greaterThanOrEqualTo(48));

    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.byKey(const Key('nav-home')), findsOneWidget);
  });

  testWidgets('Edit Family routes to the family edit screen', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    await _goTo(tester, '/profile');
    await tester.ensureVisible(find.byKey(const Key('edit-family-button')));
    await tester.tap(find.byKey(const Key('edit-family-button')));
    await tester.pumpAndSettle();

    expect(find.byType(FamilyEditScreen), findsOneWidget);
  });

  testWidgets('Change Photo opens the picker immediately', (
    WidgetTester tester,
  ) async {
    final _CountingPhotoPicker picker = _CountingPhotoPicker();
    await pumpSaanjhApp(
      tester,
      photoPickerServiceOverride: picker,
      photoFileServiceOverride: const _ManagedPhotoFileService(),
    );
    await _goTo(tester, '/family/edit/$samplePatientMeeraId');

    final FamilyMember member =
        SampleData.create().familyMembersByPatient[samplePatientMeeraId]!.first;
    await tester.ensureVisible(
      find.byKey(Key('family-change-photo-${member.id}')),
    );
    await tester.tap(find.byKey(Key('family-change-photo-${member.id}')));
    await tester.pumpAndSettle();

    expect(picker.calls, 1);
    expect(find.byKey(const Key('family-name-field')), findsOneWidget);
  });

  testWidgets('Delete confirms and removes the family row', (
    WidgetTester tester,
  ) async {
    final SampleData sample = SampleData.create();
    final FamilyMember member =
        sample.familyMembersByPatient[samplePatientMeeraId]!.first;
    late final _RecordingFamilyRepository repository;

    await pumpSaanjhApp(
      tester,
      sampleOverride: sample,
      familyRepositoryBuilder: (Ref ref) {
        repository = _RecordingFamilyRepository(
          ref.watch(sampleDataProvider),
          ref.watch(dataAuthorizerProvider),
          const _ManagedPhotoFileService(),
        );
        return repository;
      },
    );
    await _goTo(tester, '/family/edit/$samplePatientMeeraId');

    await tester.ensureVisible(find.byKey(Key('family-delete-${member.id}')));
    await tester.tap(find.byKey(Key('family-delete-${member.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(repository.deletedId, member.id);
    expect(find.byKey(Key('family-delete-${member.id}')), findsNothing);
  });

  testWidgets('Add Family Member saves a new row', (WidgetTester tester) async {
    late final _RecordingFamilyRepository repository;

    await pumpSaanjhApp(
      tester,
      familyRepositoryBuilder: (Ref ref) {
        repository = _RecordingFamilyRepository(
          ref.watch(sampleDataProvider),
          ref.watch(dataAuthorizerProvider),
          const _ManagedPhotoFileService(),
        );
        return repository;
      },
    );
    await _goTo(tester, '/family/edit/$samplePatientMeeraId');

    await tester.ensureVisible(find.byKey(const Key('family-add-member')));
    await tester.tap(find.byKey(const Key('family-add-member')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('family-name-field')),
      'New family member',
    );
    await tester.ensureVisible(find.byKey(const Key('family-save')));
    await tester.tap(find.byKey(const Key('family-save')));
    await tester.pumpAndSettle();

    expect(repository.saved, isNotNull);
    expect(repository.saved!.name, 'New family member');
    expect(repository.saved!.patientId, samplePatientMeeraId);
    expect(find.text('New family member'), findsOneWidget);
  });

  testWidgets('Delete Profile clears the session and returns to onboarding', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    await _goTo(tester, '/profile');
    await tester.ensureVisible(find.byKey(const Key('profile-delete-button')));
    await tester.tap(find.byKey(const Key('profile-delete-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });
}
