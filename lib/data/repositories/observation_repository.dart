import 'package:dementia_care/data/models/observation.dart';

abstract interface class ObservationRepository {
  Future<List<Observation>> getObservations(String patientId);

  Stream<List<Observation>> watchObservations(String patientId);

  Future<void> addObservation(Observation observation);
}
