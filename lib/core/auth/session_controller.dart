import 'package:dementia_care/core/auth/app_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Patient Mode is the only mode, so the controller has nothing to switch.
class SessionController extends Notifier<AppSession> {
  @override
  AppSession build() => const AppSession();

  /// Null sends the router back to onboarding; a new profile id opens home.
  void setPatientId(String? patientId) {
    state = AppSession(patientId: patientId);
  }
}

final sessionControllerProvider =
    NotifierProvider<SessionController, AppSession>(SessionController.new);

/// Caregiver-only gate. Set only after the PIN matches; never persisted.
final NotifierProvider<AssistantGate, bool> assistantUnlockedProvider =
    NotifierProvider<AssistantGate, bool>(AssistantGate.new);

class AssistantGate extends Notifier<bool> {
  @override
  bool build() => false;

  bool get isUnlocked => state;

  void unlock() => state = true;
}

/// A [Listenable] for GoRouter refresh. GoRouter re-evaluates redirects when
/// this notifies.
final routerRefreshProvider = Provider<ChangeNotifier>((Ref ref) {
  final notifier = ValueNotifier<int>(0);
  ref.listen<AppSession>(sessionControllerProvider, (_, _) {
    notifier.value++;
  });
  ref.listen<bool>(assistantUnlockedProvider, (_, _) {
    notifier.value++;
  });
  ref.onDispose(notifier.dispose);
  return notifier;
});
