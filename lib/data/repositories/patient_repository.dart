import 'package:dementia_care/data/models/patient.dart';

/// Read access to the one patient whose activities this device shows.
abstract interface class PatientRepository {
  Future<Patient?> getPatient(String patientId);
}
