import 'package:dementia_care/core/auth/app_session.dart';
import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ActiveActor {
  const ActiveActor({required this.userId, required this.role});

  final String userId;
  final UserRole role;
}

/// Local demo actor mapping. Phase 2 has no cloud auth; protected areas are
/// gated by a device PIN and mapped to the bundled sample identities.
final activeActorProvider = Provider<ActiveActor?>((Ref ref) {
  final AppSession session = ref.watch(sessionControllerProvider);
  return switch (session.role) {
    AppAccessRole.caregiver => const ActiveActor(
        userId: sampleCaregiverId,
        role: UserRole.caregiver,
      ),
    AppAccessRole.doctor => const ActiveActor(
        userId: sampleDoctorId,
        role: UserRole.doctor,
      ),
    _ => null,
  };
});
