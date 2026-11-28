import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/data/repositories/patient_repository.dart';

class SqlitePatientRepository implements PatientRepository {
  SqlitePatientRepository(this._db, this._auth);

  final AppDatabase _db;
  final DataAuthorizer _auth;

  @override
  Future<Patient?> getPatient(String patientId) async {
    await _auth.requirePatientAccess(patientId);
    final PatientRow? row = await (_db.select(
      _db.patientRows,
    )..where((PatientRows table) => table.id.equals(patientId))).getSingleOrNull();
    return row?.toModel();
  }
}
