import 'dart:io';

import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/local/sqlite_family_repository.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/photo_consent.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late SampleData sample;
  late SqliteFamilyRepository repo;
  late Directory tempDir;
  late _TestPhotoFileService files;

  setUp(() async {
    sample = SampleData.create(now: DateTime(2026, 5, 20));
    db = AppDatabase(NativeDatabase.memory());
    await db.seedIfEmpty(sample);
    tempDir = await Directory.systemTemp.createTemp('saanjh-photo-test-');
    files = _TestPhotoFileService(tempDir);
    final auth = DataAuthorizer(
      actorLookup: () => const DataActor.user(userId: sampleCaregiverId, role: UserRole.caregiver),
      canAccessAssignedPatient: (String patientId, DataActor a) async {
        if (a.role == null) return false;
        final row = await (db.select(db.patientAssignments)
              ..where((t) => t.patientId.equals(patientId) & t.userId.equals(a.userId) & t.role.equals(a.role!.id)))
            .getSingleOrNull();
        return row != null;
      },
    );
    repo = SqliteFamilyRepository(db, auth, files);
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('photo save without consent is blocked at repository', () async {
    final file = File('${tempDir.path}/a.jpg')..writeAsBytesSync([1, 2, 3]);
    expect(
      () => repo.upsertFamilyMember(FamilyMember(
        id: 'f1', patientId: samplePatientMeeraId, name: 'A', relationship: Relationship.friend,
        photoStoragePath: file.path,
      )),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('photo save with consent succeeds', () async {
    final file = File('${tempDir.path}/b.jpg')..writeAsBytesSync([1, 2, 3]);
    await repo.upsertFamilyMember(FamilyMember(
      id: 'f2', patientId: samplePatientMeeraId, name: 'B', relationship: Relationship.friend,
      photoStoragePath: file.path,
      consent: PhotoConsent(recordedAt: DateTime(2026, 1, 1), recordedByName: sampleCaregiverName, patientOrGuardianConfirmed: true, personPicturedConfirmed: true),
    ));
    final saved = await repo.getFamilyMember(samplePatientMeeraId, 'f2');
    expect(saved?.canShowPhoto, isTrue);
  });

  test('photo replacement and deletion clean up old managed files', () async {
    final oldFile = File('${tempDir.path}/old.jpg')..writeAsBytesSync([1]);
    final newFile = File('${tempDir.path}/new.jpg')..writeAsBytesSync([2]);
    final member = FamilyMember(
      id: 'f3', patientId: samplePatientMeeraId, name: 'C', relationship: Relationship.friend,
      photoStoragePath: oldFile.path,
      consent: PhotoConsent(recordedAt: DateTime(2026, 1, 1), recordedByName: sampleCaregiverName, patientOrGuardianConfirmed: true, personPicturedConfirmed: true),
    );
    await repo.upsertFamilyMember(member);
    await repo.upsertFamilyMember(member.copyWith(photoStoragePath: newFile.path));
    expect(await oldFile.exists(), isFalse);
    expect(await newFile.exists(), isTrue);

    await repo.deleteFamilyMember(samplePatientMeeraId, 'f3');
    expect(await newFile.exists(), isFalse);
  });

  test('failed save with invalid consent does not corrupt existing member', () async {
    final oldFile = File('${tempDir.path}/keep.jpg')..writeAsBytesSync([1]);
    final member = FamilyMember(
      id: 'f4', patientId: samplePatientMeeraId, name: 'Keep', relationship: Relationship.friend,
      photoStoragePath: oldFile.path,
      consent: PhotoConsent(recordedAt: DateTime(2026, 1, 1), recordedByName: sampleCaregiverName, patientOrGuardianConfirmed: true, personPicturedConfirmed: true),
    );
    await repo.upsertFamilyMember(member);
    await expectLater(
      repo.upsertFamilyMember(member.copyWith(photoStoragePath: '${tempDir.path}/bad.jpg', clearConsent: true)),
      throwsA(isA<ArgumentError>()),
    );
    final after = await repo.getFamilyMember(samplePatientMeeraId, 'f4');
    expect(after?.photoStoragePath, oldFile.path);
    expect(after?.consent?.isValid, isTrue);
    expect(await oldFile.exists(), isTrue);
  });

  test('repository rejects unmanaged photo paths', () async {
    final outside = File('${Directory.systemTemp.path}/outside.jpg')..writeAsBytesSync([9]);
    addTearDown(() async { if (await outside.exists()) await outside.delete(); });
    expect(
      () => repo.upsertFamilyMember(FamilyMember(
        id: 'f5', patientId: samplePatientMeeraId, name: 'Outside', relationship: Relationship.friend,
        photoStoragePath: outside.path,
        consent: PhotoConsent(recordedAt: DateTime(2026, 1, 1), recordedByName: sampleCaregiverName, patientOrGuardianConfirmed: true, personPicturedConfirmed: true),
      )),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('orphan cleanup removes only unreferenced managed files', () async {
    final referenced = File('${tempDir.path}/referenced.jpg')..writeAsBytesSync([1]);
    final orphan = File('${tempDir.path}/orphan.jpg')..writeAsBytesSync([2]);
    await repo.upsertFamilyMember(FamilyMember(
      id: 'f6', patientId: samplePatientMeeraId, name: 'Ref', relationship: Relationship.friend,
      photoStoragePath: referenced.path,
      consent: PhotoConsent(recordedAt: DateTime(2026, 1, 1), recordedByName: sampleCaregiverName, patientOrGuardianConfirmed: true, personPicturedConfirmed: true),
    ));
    final deleted = await files.cleanupOrphanedPhotos(
      {referenced.path},
      directory: tempDir,
    );
    expect(deleted, 1);
    expect(await referenced.exists(), isTrue);
    expect(await orphan.exists(), isFalse);
  });

  test('family cleanup keeps memory lane pictures', () async {
    final memory = File('${tempDir.path}/memory.jpg')..writeAsBytesSync([3]);
    final orphan = File('${tempDir.path}/orphan-memory.jpg')..writeAsBytesSync([4]);

    final deleted = await repo.cleanupOrphanedPhotos(
      referencedPaths: <String>{memory.path},
    );

    expect(deleted, 1);
    expect(await memory.exists(), isTrue);
    expect(await orphan.exists(), isFalse);
  });
}

class _TestPhotoFileService extends PhotoFileService {
  _TestPhotoFileService(this.dir);
  final Directory dir;
  @override
  Future<bool> isManagedPhotoPath(String? path) async {
    if (path == null) return false;
    return path.startsWith(dir.path);
  }

  @override
  Future<int> cleanupOrphanedPhotos(
    Set<String> referencedPaths, {
    Directory? directory,
  }) {
    return super.cleanupOrphanedPhotos(
      referencedPaths,
      directory: directory ?? dir,
    );
  }
}
