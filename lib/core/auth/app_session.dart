/// The app opens directly in Patient Mode. There is no role switcher and no
/// staff login; the session only remembers whose activities these are.
class AppSession {
  const AppSession({this.patientId});

  final String? patientId;

  bool get isPatient => true;
}
