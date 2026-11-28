import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/models/reminiscence_image.dart';
import 'package:dementia_care/data/repositories/reminiscence_repository.dart';
import 'package:drift/drift.dart';

class SqliteReminiscenceRepository implements ReminiscenceRepository {
  SqliteReminiscenceRepository(this._db, this._auth, this._files);

  final AppDatabase _db;
  final DataAuthorizer _auth;
  final PhotoFileService _files;

  @override
  Future<List<ReminiscenceImage>> getImages(String patientId) async {
    await _auth.requirePatientAccess(patientId);
    final List<ReminiscenceRow> rows = await _query(patientId).get();
    return rows.map((ReminiscenceRow row) => row.toModel()).toList();
  }

  @override
  Stream<List<ReminiscenceImage>> watchImages(String patientId) async* {
    await _auth.requirePatientAccess(patientId);
    await for (final List<ReminiscenceRow> rows in _query(patientId).watch()) {
      await _auth.requirePatientAccess(patientId);
      yield rows.map((ReminiscenceRow row) => row.toModel()).toList();
    }
  }

  @override
  Future<void> saveImage(ReminiscenceImage image) async {
    await _auth.requirePatientAccess(image.patientId, write: true);
    if (!await _files.isManagedPhotoPath(image.imagePath)) {
      throw ArgumentError('Image must be stored in app-managed storage.');
    }
    final ReminiscenceRow? stored = await (_db.select(_db.reminiscenceRows)
          ..where((ReminiscenceRows table) => table.id.equals(image.id)))
        .getSingleOrNull();
    if (stored != null && stored.patientId != image.patientId) {
      throw ArgumentError('Image belongs to another patient.');
    }

    await _db
        .into(_db.reminiscenceRows)
        .insertOnConflictUpdate(
          ReminiscenceRowsCompanion.insert(
            id: image.id,
            patientId: stored?.patientId ?? image.patientId,
            imagePath: image.imagePath,
            caption: image.caption,
          ),
        );

    // Only drop the old file once the new row is safely committed.
    if (stored != null && stored.imagePath != image.imagePath) {
      await _files.deleteManagedPhoto(stored.imagePath);
    }
  }

  @override
  Future<void> deleteImage(String patientId, String id) async {
    await _auth.requirePatientAccess(patientId, write: true);
    final ReminiscenceRow? stored = await (_db.select(_db.reminiscenceRows)
          ..where(
            (ReminiscenceRows table) =>
                table.id.equals(id) & table.patientId.equals(patientId),
          ))
        .getSingleOrNull();
    await (_db.delete(_db.reminiscenceRows)..where(
          (ReminiscenceRows table) =>
              table.id.equals(id) & table.patientId.equals(patientId),
        ))
        .go();
    if (stored != null) {
      await _files.deleteManagedPhoto(stored.imagePath);
    }
  }

  SimpleSelectStatement<ReminiscenceRows, ReminiscenceRow> _query(
    String patientId,
  ) {
    final SimpleSelectStatement<ReminiscenceRows, ReminiscenceRow> query =
        _db.select(_db.reminiscenceRows)
          ..where((ReminiscenceRows table) => table.patientId.equals(patientId))
          ..orderBy(<OrderClauseGenerator<ReminiscenceRows>>[
            (ReminiscenceRows table) => OrderingTerm.asc(table.id),
          ]);
    return query;
  }
}
