import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/data/repositories/patient_repository.dart';
import 'package:dementia_care/data/sample/sample_data.dart';

class SamplePatientRepository implements PatientRepository {
  SamplePatientRepository(this._data, this._auth);

  final SampleData _data;
  final DataAuthorizer _auth;

  @override
  Future<Patient?> getPatient(String patientId) async {
    await _auth.requirePatientAccess(patientId);
    return _data.patientById(patientId);
  }
}
