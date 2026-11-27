import 'package:dementia_care/core/auth/active_actor.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final caregiverPatientsProvider = FutureProvider<List<Patient>>((ref) {
  final ActiveActor? actor = ref.watch(activeActorProvider);
  if (actor == null || actor.role != UserRole.caregiver) {
    return const <Patient>[];
  }
  return ref
      .watch(patientRepositoryProvider)
      .getPatientsForCaregiver(actor.userId);
});
