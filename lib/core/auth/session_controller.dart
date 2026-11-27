import 'package:dementia_care/core/auth/app_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SessionController extends Notifier<AppSession> {
  @override
  AppSession build() => const AppSession.signedOut();

  void enterPatientMode({String? patientId}) {
    state = AppSession.patient(patientId: patientId);
  }

  void signInCaregiver() {
    state = const AppSession.caregiver();
  }

  void signInDoctor() {
    state = const AppSession.doctor();
  }

  void signOut() {
    state = const AppSession.signedOut();
  }
}

final sessionControllerProvider =
    NotifierProvider<SessionController, AppSession>(SessionController.new);

/// A [Listenable] for GoRouter refresh. GoRouter re-evaluates redirects when
/// this notifies.
final routerRefreshProvider = Provider<ChangeNotifier>((Ref ref) {
  final notifier = ValueNotifier<int>(0);
  ref.listen<AppSession>(sessionControllerProvider, (_, _) {
    notifier.value++;
  });
  ref.onDispose(notifier.dispose);
  return notifier;
});
