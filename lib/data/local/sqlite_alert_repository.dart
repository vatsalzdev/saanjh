import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/models/alert_record.dart';
import 'package:dementia_care/data/repositories/alert_repository.dart';
import 'package:drift/drift.dart';

class SqliteAlertRepository implements AlertRepository {
  SqliteAlertRepository(this._db, this._auth);

  final AppDatabase _db;
  final DataAuthorizer _auth;

  @override
  Future<List<AlertRecord>> getAlerts(String patientId) async {
    await _auth.requirePatientAccess(patientId);
    final List<AlertRow> rows = await _query(patientId).get();
    return rows.map((AlertRow row) => row.toModel()).toList();
  }

  @override
  Stream<List<AlertRecord>> watchAlerts(String patientId) async* {
    await _auth.requirePatientAccess(patientId);
    await for (final List<AlertRow> rows in _query(patientId).watch()) {
      await _auth.requirePatientAccess(patientId);
      yield rows.map((AlertRow row) => row.toModel()).toList();
    }
  }

  @override
  Future<void> updateAlertState({
    required String patientId,
    required String alertId,
    required AlertState state,
    DateTime? reviewedAt,
    String? reviewedBy,
  }) async {
    await _auth.requireCaregiverWrite(patientId);
    await (_db.update(_db.alertRows)..where(
          (AlertRows table) =>
              table.id.equals(alertId) & table.patientId.equals(patientId),
        ))
        .write(
          AlertRowsCompanion(
            state: Value<String>(state.id),
            reviewedAt: Value<DateTime?>(reviewedAt),
            reviewedBy: Value<String?>(reviewedBy),
          ),
        );
  }

  SimpleSelectStatement<AlertRows, AlertRow> _query(String patientId) {
    final SimpleSelectStatement<AlertRows, AlertRow> query =
        _db.select(_db.alertRows)
          ..where((AlertRows table) => table.patientId.equals(patientId))
          ..orderBy(<OrderClauseGenerator<AlertRows>>[
            (AlertRows table) => OrderingTerm.desc(table.createdAt),
          ]);
    return query;
  }
}
