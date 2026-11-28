import 'package:dementia_care/core/auth/app_session.dart';
import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

DataActor? _actorFromSession(AppSession session) {
  final String? patientId = session.patientId;
  if (patientId == null) {
    return null;
  }
  return DataActor.patient(patientId);
}

/// Patient-only authorizer. A patient can reach exactly their own data; there
/// are no assignments or staff roles to consult.
final dataAuthorizerProvider = Provider<DataAuthorizer>((Ref ref) {
  return DataAuthorizer(
    actorLookup: () => _actorFromSession(ref.read(sessionControllerProvider)),
    canAccessAssignedPatient: (String patientId, DataActor actor) async => false,
  );
});

final sampleDataAuthorizerProvider = Provider<DataAuthorizer>((Ref ref) {
  return DataAuthorizer(
    actorLookup: () => _actorFromSession(ref.read(sessionControllerProvider)),
    canAccessAssignedPatient: (String patientId, DataActor actor) async => false,
  );
});
