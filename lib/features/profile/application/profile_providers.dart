import 'package:dementia_care/core/auth/app_session.dart';
import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/data/models/user_profile.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/features/family/application/family_providers.dart';
import 'package:dementia_care/features/profile/application/family_generator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The single local profile, or null before onboarding.
final profileProvider = FutureProvider<UserProfile?>((Ref ref) {
  // A new patient id must rebuild the profile even if onboarding saved it
  // before this provider was first watched.
  ref.watch(sessionControllerProvider.select((AppSession session) => session.patientId));
  return ref.watch(profileRepositoryProvider).getProfile();
});

/// Saves the profile and rebuilds its generated family in one step.
Future<void> persistProfile(WidgetRef ref, UserProfile profile) async {
  await ref.read(profileRepositoryProvider).saveProfile(profile);
  // Authorisation follows the active patient, so switch before writing family.
  ref.read(sessionControllerProvider.notifier).setPatientId(profile.id);
  await ref.read(familyRepositoryProvider).replaceGeneratedFamily(
    profile.id,
    FamilyGenerator.generate(profile),
  );
  ref.invalidate(profileProvider);
  // Sample repositories emit once; refresh the list after a rebuild.
  ref.invalidate(familyMembersProvider(profile.id));
}
