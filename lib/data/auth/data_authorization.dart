import 'package:dementia_care/data/models/user_role.dart';

class UnauthorizedDataAccessException implements Exception {
  UnauthorizedDataAccessException(this.message);
  final String message;
  @override
  String toString() => 'UnauthorizedDataAccessException: $message';
}

class DataActor {
  DataActor.patient(String patientId)
      : userId = patientId,
        role = null,
        patientId = patientId,
        isPatient = true;

  const DataActor.user({required this.userId, required this.role})
      : patientId = null,
        isPatient = false;

  final String userId;
  final UserRole? role;
  final String? patientId;
  final bool isPatient;
}

typedef ActiveDataActorLookup = DataActor? Function();
typedef PatientAssignmentLookup =
    Future<bool> Function(String patientId, DataActor actor);

class DataAuthorizer {
  DataAuthorizer({
    required this._actorLookup,
    required this._canAccessAssignedPatient,
  });

  final ActiveDataActorLookup _actorLookup;
  final PatientAssignmentLookup _canAccessAssignedPatient;

  DataActor requireActor() {
    final DataActor? actor = _actorLookup();
    if (actor == null) {
      throw UnauthorizedDataAccessException('No active session.');
    }
    return actor;
  }

  Future<DataActor> requirePatientAccess(
    String patientId, {
    bool write = false,
  }) async {
    final DataActor actor = requireActor();
    if (actor.isPatient) {
      if (actor.patientId != patientId) {
        throw UnauthorizedDataAccessException('Patient access denied.');
      }
      return actor;
    }
    final bool allowed = await _canAccessAssignedPatient(patientId, actor);
    if (!allowed) {
      throw UnauthorizedDataAccessException('Patient access denied.');
    }
    if (write && actor.role == UserRole.doctor) {
      throw UnauthorizedDataAccessException('Doctor write access denied.');
    }
    return actor;
  }

  Future<DataActor> requireCaregiverWrite(String patientId) async {
    final DataActor actor = await requirePatientAccess(patientId, write: true);
    if (actor.role != UserRole.caregiver) {
      throw UnauthorizedDataAccessException('Caregiver access required.');
    }
    return actor;
  }
}
