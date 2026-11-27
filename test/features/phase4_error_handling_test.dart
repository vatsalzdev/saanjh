import 'dart:io';

import 'package:dementia_care/core/media/photo_picker.dart';
import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/data/auth/authorization_provider.dart';
import 'package:dementia_care/data/models/alert_record.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/data/repositories/alert_repository.dart';
import 'package:dementia_care/data/repositories/family_repository.dart';
import 'package:dementia_care/data/sample/sample_alert_repository.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/data/sample/sample_family_repository.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

Future<void> _openCaregiverPatient(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('role-caregiver')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('role-caregiver')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('pin-verify-field')), '1234');
  await tester.tap(find.byKey(const Key('pin-verify-submit')));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Meera Sharma'));
  await tester.tap(find.text('Meera Sharma'));
  await tester.pumpAndSettle();
}

class _ThrowingAlertRepository implements AlertRepository {
  const _ThrowingAlertRepository(this._inner);

  final AlertRepository _inner;

  @override
  Future<List<AlertRecord>> getAlerts(String patientId) =>
      _inner.getAlerts(patientId);

  @override
  Stream<List<AlertRecord>> watchAlerts(String patientId) =>
      _inner.watchAlerts(patientId);

  @override
  Future<void> updateAlertState({
    required String patientId,
    required String alertId,
    required AlertState state,
    DateTime? reviewedAt,
    String? reviewedBy,
  }) async {
    throw StateError('alert update failed');
  }
}

class _RecordingPhotoFileService extends PhotoFileService {
  const _RecordingPhotoFileService(this.files);

  final Map<String, List<int>> files;

  @override
  Future<bool> isManagedPhotoPath(String? path) async =>
      path != null && path.startsWith('/fake/');

  @override
  Future<void> deleteManagedPhoto(String? path) async {
    if (path != null) files.remove(path);
  }

  @override
  Future<int> cleanupOrphanedPhotos(
    Set<String> referencedPaths, {
    Directory? directory,
  }) async {
    final List<String> stale = files.keys
        .where((String path) => !referencedPaths.contains(path))
        .toList();
    for (final String path in stale) {
      files.remove(path);
    }
    return stale.length;
  }
}

class _NewPhotoPicker implements PhotoPickerService {
  const _NewPhotoPicker(this.files);

  final Map<String, List<int>> files;

  @override
  Future<String?> pickAndStore() async {
    files['/fake/new.jpg'] = <int>[1, 2, 3];
    return '/fake/new.jpg';
  }
}

class _FailsAfterCommitFamilyRepository implements FamilyRepository {
  const _FailsAfterCommitFamilyRepository(this._inner);

  final FamilyRepository _inner;

  @override
  Future<List<FamilyMember>> getFamilyMembers(String patientId) =>
      _inner.getFamilyMembers(patientId);

  @override
  Stream<List<FamilyMember>> watchFamilyMembers(String patientId) =>
      _inner.watchFamilyMembers(patientId);

  @override
  Future<void> upsertFamilyMember(FamilyMember member) async {
    await _inner.upsertFamilyMember(member);
    throw StateError('post-commit cleanup failed');
  }

  @override
  Future<void> deleteFamilyMember(String patientId, String memberId) =>
      _inner.deleteFamilyMember(patientId, memberId);

  @override
  Future<FamilyMember?> getFamilyMember(String patientId, String memberId) =>
      _inner.getFamilyMember(patientId, memberId);

  @override
  Future<int> cleanupOrphanedPhotos() => _inner.cleanupOrphanedPhotos();
}

SampleData _sampleWithManagedPriyaPhoto() {
  final SampleData base = SampleData.create();
  final FamilyMember priya = base.familyMembersByPatient[samplePatientMeeraId]!
      .firstWhere((FamilyMember member) => member.id == 'family_priya');
  return SampleData(
    patients: base.patients,
    familyMembersByPatient: <String, List<FamilyMember>>{
      ...base.familyMembersByPatient,
      samplePatientMeeraId: <FamilyMember>[
        FamilyMember(
          id: priya.id,
          patientId: priya.patientId,
          name: priya.name,
          relationship: priya.relationship,
          photoStoragePath: '/fake/old.jpg',
          consent: priya.consent,
        ),
        ...base.familyMembersByPatient[samplePatientMeeraId]!
            .where((FamilyMember member) => member.id != priya.id),
      ],
    },
    sessions: base.sessions,
    observations: base.observations,
    alerts: base.alerts,
    settingsByPatient: base.settingsByPatient,
    caregiverAssignments: base.caregiverAssignments,
    doctorAssignments: base.doctorAssignments,
  );
}

void main() {
  testWidgets('alert update failure shows a gentle note', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(
      tester,
      pinConfigured: true,
      alertRepositoryBuilder: (Ref ref) => _ThrowingAlertRepository(
        SampleAlertRepository(
          ref.watch(sampleDataProvider),
          ref.watch(sampleDataAuthorizerProvider),
        ),
      ),
    );
    await _openCaregiverPatient(tester);

    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    );
    final Key action = const Key('alert-action-demo_alert_01');
    await tester.ensureVisible(find.byKey(action));
    await tester.tap(find.byKey(action));
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorGeneric), findsOneWidget);
  });

  testWidgets('post-commit cleanup failure keeps the saved photo', (
    WidgetTester tester,
  ) async {
    final _RecordingPhotoFileService files = _RecordingPhotoFileService(
      <String, List<int>>{'/fake/old.jpg': <int>[1]},
    );
    await pumpSaanjhApp(
      tester,
      pinConfigured: true,
      sampleOverride: _sampleWithManagedPriyaPhoto(),
      photoPickerServiceOverride: _NewPhotoPicker(files.files),
      photoFileServiceOverride: files,
      familyRepositoryBuilder: (Ref ref) =>
          _FailsAfterCommitFamilyRepository(
        SampleFamilyRepository(
          ref.watch(sampleDataProvider),
          ref.watch(sampleDataAuthorizerProvider),
          files,
        ),
      ),
    );
    await _openCaregiverPatient(tester);

    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    );
    await tester.ensureVisible(find.byKey(const Key('family-edit-family_priya')));
    await tester.tap(find.byKey(const Key('family-edit-family_priya')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('family-photo-pick')));
    await tester.tap(find.byKey(const Key('family-photo-pick')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l10n.consentPatientCheckbox));
    await tester.tap(find.text(l10n.consentPatientCheckbox));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l10n.consentPicturedCheckbox));
    await tester.tap(find.text(l10n.consentPicturedCheckbox));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('family-save')));
    await tester.tap(find.byKey(const Key('family-save')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.familySaveError), findsOneWidget);
    expect(files.files.containsKey('/fake/new.jpg'), isTrue);
  });
}
