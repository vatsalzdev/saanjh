import 'package:dementia_care/data/models/user_profile.dart';

/// Read and write the single local profile.
abstract interface class ProfileRepository {
  Future<UserProfile?> getProfile();

  Stream<UserProfile?> watchProfile();

  Future<void> saveProfile(UserProfile profile);

  /// Deletes the profile and every row owned by it. Database triggers cascade
  /// sessions, family members, settings, observations and alerts.
  Future<void> deleteProfile(String profileId);
}
