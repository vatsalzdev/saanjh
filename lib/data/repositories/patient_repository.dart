import 'package:dementia_care/data/models/patient.dart';

/// Read access to patients, always scoped by an assignment.
///
/// Implementations must never return a patient the signed-in user is not
/// assigned to. UI hiding is not authorization.
abstract interface class PatientRepository {
  Future<Patient?> getPatient(String patientId);

  Future<List<Patient>> getPatientsForCaregiver(String caregiverId);

  Future<List<Patient>> getPatientsForDoctor(String doctorId);

  Stream<List<Patient>> watchPatientsForCaregiver(String caregiverId);

  Stream<List<Patient>> watchPatientsForDoctor(String doctorId);
}
