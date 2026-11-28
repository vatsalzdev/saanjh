import 'dart:convert';

import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/repositories/family_repository.dart';
import 'package:drift/drift.dart';

class SqliteFamilyRepository implements FamilyRepository {
  SqliteFamilyRepository(this._db, this._auth, this._files);

  final AppDatabase _db;
  final DataAuthorizer _auth;
  final PhotoFileService _files;

  @override
  Future<List<FamilyMember>> getFamilyMembers(String patientId) async {
    await _auth.requirePatientAccess(patientId);
    final List<FamilyMemberRow> rows =
        await (_db.select(_db.familyMemberRows)
              ..where(
                (FamilyMemberRows table) => table.patientId.equals(patientId),
              )
              ..orderBy(<OrderClauseGenerator<FamilyMemberRows>>[
                (FamilyMemberRows table) => OrderingTerm.asc(table.name),
              ]))
            .get();
    return rows.map((FamilyMemberRow row) => row.toModel()).toList();
  }

  @override
  Stream<List<FamilyMember>> watchFamilyMembers(String patientId) async* {
    await _auth.requirePatientAccess(patientId);
    final Stream<List<FamilyMemberRow>> rows = (_db.select(_db.familyMemberRows)
          ..where(
            (FamilyMemberRows table) => table.patientId.equals(patientId),
          )
          ..orderBy(<OrderClauseGenerator<FamilyMemberRows>>[
            (FamilyMemberRows table) => OrderingTerm.asc(table.name),
          ]))
        .watch();
    await for (final List<FamilyMemberRow> batch in rows) {
      await _auth.requirePatientAccess(patientId);
      yield batch.map((FamilyMemberRow row) => row.toModel()).toList();
    }
  }

  @override
  Future<void> upsertFamilyMember(FamilyMember member) async {
    await _auth.requirePatientAccess(member.patientId);
    final bool hasPhoto =
        member.photoStoragePath != null || member.photoAssetPath != null;
    if (hasPhoto && member.consent?.isValid != true) {
      throw ArgumentError('Photo requires valid consent.');
    }
    final String? nextPath = member.photoStoragePath;
    if (nextPath != null && !await _files.isManagedPhotoPath(nextPath)) {
      throw ArgumentError('Photo must be stored in app-managed storage.');
    }

    // Authorize against the stored row owner, not the caller-supplied ID.
    // A scoped lookup would miss rows owned by another patient and allow an
    // overwrite/reassignment through insertOnConflictUpdate.
    final FamilyMemberRow? stored = await (_db.select(_db.familyMemberRows)
          ..where((FamilyMemberRows table) => table.id.equals(member.id)))
        .getSingleOrNull();
    if (stored != null && stored.patientId != member.patientId) {
      throw ArgumentError('Family member belongs to another patient.');
    }
    final String? previousPath = stored?.photoStoragePath;

    await _db
        .into(_db.familyMemberRows)
        .insertOnConflictUpdate(
          FamilyMemberRowsCompanion.insert(
            id: member.id,
            patientId: stored?.patientId ?? member.patientId,
            name: member.name,
            relationship: member.relationship.id,
            photoAssetPath: Value<String?>(member.photoAssetPath),
            photoStoragePath: Value<String?>(member.photoStoragePath),
            isActive: Value<bool>(member.isActive),
            consentJson: Value<String?>(
              member.consent == null
                  ? null
                  : jsonEncode(member.consent!.toJson()),
            ),
          ),
        );

    if (previousPath != null && previousPath != nextPath) {
      await _files.deleteManagedPhoto(previousPath);
    }
  }

  @override
  Future<void> replaceGeneratedFamily(
    String patientId,
    List<FamilyMember> members,
  ) async {
    await _auth.requirePatientAccess(patientId);
    await _db.transaction(() async {
      await (_db.delete(_db.familyMemberRows)..where(
            (FamilyMemberRows table) =>
                table.patientId.equals(patientId) &
                table.id.like('generated_%'),
          ))
          .go();
      for (final FamilyMember member in members) {
        if (member.patientId != patientId) {
          throw ArgumentError('Generated family member belongs to another patient.');
        }
        await _db
            .into(_db.familyMemberRows)
            .insertOnConflictUpdate(
              FamilyMemberRowsCompanion.insert(
                id: member.id,
                patientId: patientId,
                name: member.name,
                relationship: member.relationship.id,
                photoAssetPath: Value<String?>(member.photoAssetPath),
                photoStoragePath: Value<String?>(member.photoStoragePath),
                isActive: Value<bool>(member.isActive),
                consentJson: Value<String?>(
                  member.consent == null
                      ? null
                      : jsonEncode(member.consent!.toJson()),
                ),
              ),
            );
      }
    });
  }

  @override
  Future<int> cleanupOrphanedPhotos({
    Set<String> referencedPaths = const <String>{},
  }) async {
    final rows = await _db.select(_db.familyMemberRows).get();
    final Set<String> referenced = <String>{
      ...referencedPaths,
      for (final row in rows)
        if (row.photoStoragePath != null && row.photoStoragePath!.isNotEmpty)
          row.photoStoragePath!,
    };
    return _files.cleanupOrphanedPhotos(referenced);
  }

  @override
  Future<void> deleteFamilyMember(String patientId, String memberId) async {
    await _auth.requirePatientAccess(patientId);
    final FamilyMember? existing = await getFamilyMember(patientId, memberId);
    await (_db.delete(_db.familyMemberRows)..where(
          (FamilyMemberRows table) =>
              table.id.equals(memberId) & table.patientId.equals(patientId),
        ))
        .go();
    await _files.deleteManagedPhoto(existing?.photoStoragePath);
  }

  @override
  Future<FamilyMember?> getFamilyMember(
    String patientId,
    String memberId,
  ) async {
    await _auth.requirePatientAccess(patientId);
    final FamilyMemberRow? row =
        await (_db.select(_db.familyMemberRows)..where(
              (FamilyMemberRows table) =>
                  table.id.equals(memberId) & table.patientId.equals(patientId),
            ))
            .getSingleOrNull();
    return row?.toModel();
  }
}
