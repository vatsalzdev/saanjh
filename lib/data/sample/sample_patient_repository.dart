import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/data/models/user_role.dart';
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

  @override
  Future<List<Patient>> getPatientsForCaregiver(String caregiverId) async {
    final actor = _auth.requireActor();
    if (actor.isPatient || actor.userId != caregiverId || actor.role != UserRole.caregiver) {
      throw UnauthorizedDataAccessException('Caregiver access denied.');
    }
    return _patientsFor(_data.caregiverAssignments[caregiverId]);
  }

  @override
  Future<List<Patient>> getPatientsForDoctor(String doctorId) async {
    final actor = _auth.requireActor();
    if (actor.isPatient || actor.userId != doctorId || actor.role != UserRole.doctor) {
      throw UnauthorizedDataAccessException('Doctor access denied.');
    }
    return _patientsFor(_data.doctorAssignments[doctorId]);
  }

  @override
  Stream<List<Patient>> watchPatientsForCaregiver(String caregiverId) async* {
    yield await getPatientsForCaregiver(caregiverId);
  }

  @override
  Stream<List<Patient>> watchPatientsForDoctor(String doctorId) async* {
    yield await getPatientsForDoctor(doctorId);
  }

  List<Patient> _patientsFor(List<String>? patientIds) {
    if (patientIds == null) {
      return const <Patient>[];
    }
    return <Patient>[
      for (final String id in patientIds)
        if (_data.patientById(id) case final Patient patient) patient,
    ];
  }
}
