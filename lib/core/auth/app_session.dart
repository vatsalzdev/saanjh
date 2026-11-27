/// The active local session. This app has no cloud auth; the session is a
/// device-local role gate backed by the caregiver PIN for protected areas.
enum AppAccessRole { patient, caregiver, doctor }

class AppSession {
  const AppSession._({
    required this.role,
    required this.isAuthenticated,
    this.patientId,
  });

  const AppSession.signedOut()
      : this._(role: null, isAuthenticated: false, patientId: null);

  const AppSession.patient({String? patientId})
      : this._(
          role: AppAccessRole.patient,
          isAuthenticated: true,
          patientId: patientId,
        );

  const AppSession.caregiver()
      : this._(role: AppAccessRole.caregiver, isAuthenticated: true);

  const AppSession.doctor()
      : this._(role: AppAccessRole.doctor, isAuthenticated: true);

  final AppAccessRole? role;
  final bool isAuthenticated;
  final String? patientId;

  bool get isSignedOut => role == null || !isAuthenticated;
  bool get isPatient => role == AppAccessRole.patient && isAuthenticated;
  bool get isCaregiver => role == AppAccessRole.caregiver && isAuthenticated;
  bool get isDoctor => role == AppAccessRole.doctor && isAuthenticated;
}
