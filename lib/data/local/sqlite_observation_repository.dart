import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/models/observation.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/data/repositories/observation_repository.dart';
import 'package:drift/drift.dart';

class SqliteObservationRepository implements ObservationRepository {
  SqliteObservationRepository(this._db, this._auth);

  final AppDatabase _db;
  final DataAuthorizer _auth;

  @override
  Future<List<Observation>> getObservations(String patientId) async {
    await _auth.requirePatientAccess(patientId);
    final List<ObservationRow> rows = await _query(patientId).get();
    return rows.map((ObservationRow row) => row.toModel()).toList();
  }

  @override
  Stream<List<Observation>> watchObservations(String patientId) async* {
    await _auth.requirePatientAccess(patientId);
    await for (final List<ObservationRow> rows in _query(patientId).watch()) {
      await _auth.requirePatientAccess(patientId);
      yield rows.map((ObservationRow row) => row.toModel()).toList();
    }
  }

  @override
  Future<void> addObservation(Observation observation) async {
    final actor = await _auth.requireCaregiverWrite(observation.patientId);
    if (actor.userId != observation.authorUserId || observation.authorRole != UserRole.caregiver) {
      throw UnauthorizedDataAccessException('Observation author mismatch.');
    }
    await _db
        .into(_db.observationRows)
        .insertOnConflictUpdate(
          ObservationRowsCompanion.insert(
            id: observation.id,
            patientId: observation.patientId,
            authorUserId: observation.authorUserId,
            authorName: observation.authorName,
            authorRole: observation.authorRole.id,
            body: observation.text,
            createdAt: observation.createdAt,
          ),
        );
  }

  SimpleSelectStatement<ObservationRows, ObservationRow> _query(
    String patientId,
  ) {
    final SimpleSelectStatement<ObservationRows, ObservationRow> query =
        _db.select(_db.observationRows)
          ..where(
            (ObservationRows table) => table.patientId.equals(patientId),
          )
          ..orderBy(<OrderClauseGenerator<ObservationRows>>[
            (ObservationRows table) => OrderingTerm.desc(table.createdAt),
          ]);
    return query;
  }
}
