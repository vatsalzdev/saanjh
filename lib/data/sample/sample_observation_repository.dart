import 'dart:async';

import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/models/observation.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/data/repositories/observation_repository.dart';
import 'package:dementia_care/data/sample/sample_data.dart';

class SampleObservationRepository implements ObservationRepository {
  SampleObservationRepository(SampleData data, this._auth)
    : _observations = List<Observation>.of(data.observations);

  final List<Observation> _observations;
  final DataAuthorizer _auth;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Future<List<Observation>> getObservations(String patientId) async {
    await _auth.requirePatientAccess(patientId);
    return _for(patientId);
  }

  @override
  Stream<List<Observation>> watchObservations(String patientId) async* {
    await _auth.requirePatientAccess(patientId);
    yield _for(patientId);
    await for (final _ in _changes.stream) {
      await _auth.requirePatientAccess(patientId);
      yield _for(patientId);
    }
  }

  @override
  Future<void> addObservation(Observation observation) async {
    final actor = await _auth.requireCaregiverWrite(observation.patientId);
    if (actor.userId != observation.authorUserId || observation.authorRole != UserRole.caregiver) {
      throw UnauthorizedDataAccessException('Observation author mismatch.');
    }
    _observations.add(observation);
    _changes.add(null);
  }

  List<Observation> _for(String patientId) {
    final List<Observation> observations =
        _observations
            .where((Observation observation) => observation.patientId == patientId)
            .toList()
          ..sort(
            (Observation a, Observation b) => b.createdAt.compareTo(a.createdAt),
          );
    return observations;
  }
}
