import 'package:dementia_care/data/models/family_member.dart';

/// Family profiles used by Who Is This?.
abstract interface class FamilyRepository {
  Future<List<FamilyMember>> getFamilyMembers(String patientId);

  Stream<List<FamilyMember>> watchFamilyMembers(String patientId);

  Future<void> upsertFamilyMember(FamilyMember member);

  /// Replaces only generator-owned rows, leaving any caregiver-added people.
  Future<void> replaceGeneratedFamily(
    String patientId,
    List<FamilyMember> members,
  );

  Future<void> deleteFamilyMember(String patientId, String memberId);

  Future<FamilyMember?> getFamilyMember(String patientId, String memberId);

  /// Deletes app-managed family photo files that are no longer referenced.
  /// [referencedPaths] keeps Memory Lane photos out of this sweep.
  Future<int> cleanupOrphanedPhotos({
    Set<String> referencedPaths = const <String>{},
  });
}
