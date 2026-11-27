import 'package:dementia_care/data/models/family_member.dart';

/// Family profiles used by Who Is This?.
abstract interface class FamilyRepository {
  Future<List<FamilyMember>> getFamilyMembers(String patientId);

  Stream<List<FamilyMember>> watchFamilyMembers(String patientId);

  Future<void> upsertFamilyMember(FamilyMember member);

  Future<void> deleteFamilyMember(String patientId, String memberId);

  Future<FamilyMember?> getFamilyMember(String patientId, String memberId);

  /// Deletes app-managed family photo files that are no longer referenced.
  Future<int> cleanupOrphanedPhotos();
}
