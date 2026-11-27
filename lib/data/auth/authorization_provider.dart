import 'package:dementia_care/core/auth/app_session.dart';
import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

DataActor? _actorFromSession(AppSession session) {
  return switch (session.role) {
    AppAccessRole.patient => DataActor.patient(
        session.patientId ?? samplePatientMeeraId,
      ),
    AppAccessRole.caregiver => const DataActor.user(
        userId: sampleCaregiverId,
        role: UserRole.caregiver,
      ),
    AppAccessRole.doctor => const DataActor.user(
        userId: sampleDoctorId,
        role: UserRole.doctor,
      ),
    _ => null,
  };
}

final dataAuthorizerProvider = Provider<DataAuthorizer>((Ref ref) {
  return DataAuthorizer(
    actorLookup: () => _actorFromSession(ref.read(sessionControllerProvider)),
    canAccessAssignedPatient: (String patientId, DataActor actor) async {
      if (actor.role == null) return false;
      final AppDatabase db = ref.read(appDatabaseProvider);
      final row = await (db.select(db.patientAssignments)
            ..where(
              (PatientAssignments t) =>
                  t.patientId.equals(patientId) &
                  t.userId.equals(actor.userId) &
                  t.role.equals(actor.role!.id),
            ))
          .getSingleOrNull();
      return row != null;
    },
  );
});

final sampleDataAuthorizerProvider = Provider<DataAuthorizer>((Ref ref) {
  final SampleData sample = ref.read(sampleDataProvider);
  return DataAuthorizer(
    actorLookup: () => _actorFromSession(ref.read(sessionControllerProvider)),
    canAccessAssignedPatient: (String patientId, DataActor actor) async {
      if (actor.role == UserRole.caregiver) {
        return (sample.caregiverAssignments[actor.userId] ?? const <String>[])
            .contains(patientId);
      }
      if (actor.role == UserRole.doctor) {
        return (sample.doctorAssignments[actor.userId] ?? const <String>[])
            .contains(patientId);
      }
      return false;
    },
  );
});
