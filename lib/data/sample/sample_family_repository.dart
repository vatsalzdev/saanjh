import 'package:dementia_care/core/privacy/photo_file_service.dart';
import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/repositories/family_repository.dart';
import 'package:dementia_care/data/sample/sample_data.dart';

class SampleFamilyRepository implements FamilyRepository {
  SampleFamilyRepository(SampleData data, this._auth, [PhotoFileService? files])
    : _files = files ?? const PhotoFileService(),
      _membersByPatient = <String, List<FamilyMember>>{
        for (final MapEntry<String, List<FamilyMember>> entry
            in data.familyMembersByPatient.entries)
          entry.key: List<FamilyMember>.of(entry.value),
      };

  final Map<String, List<FamilyMember>> _membersByPatient;
  final DataAuthorizer _auth;
  final PhotoFileService _files;

  @override
  Future<List<FamilyMember>> getFamilyMembers(String patientId) async {
    await _auth.requirePatientAccess(patientId);
    return _sortedMembers(patientId);
  }

  @override
  Stream<List<FamilyMember>> watchFamilyMembers(String patientId) async* {
    yield await getFamilyMembers(patientId);
  }

  @override
  Future<void> upsertFamilyMember(FamilyMember member) async {
    await _auth.requirePatientAccess(member.patientId);
    final bool hasPhoto =
        member.photoStoragePath != null || member.photoAssetPath != null;
    if (hasPhoto && member.consent?.isValid != true) {
      throw ArgumentError('Photo requires valid consent.');
    }
    final String? nextPath = member.photoStoragePath;
    if (nextPath != null && !await _files.isManagedPhotoPath(nextPath)) {
      throw ArgumentError('Photo must be stored in app-managed storage.');
    }
    final List<FamilyMember> members = _membersByPatient.putIfAbsent(
      member.patientId,
      () => <FamilyMember>[],
    );
    final int index = members.indexWhere(
      (FamilyMember existing) => existing.id == member.id,
    );
    final String? previousPath = index >= 0 ? members[index].photoStoragePath : null;
    if (index >= 0) {
      members[index] = member;
    } else {
      members.add(member);
    }
    if (previousPath != null && previousPath != member.photoStoragePath) {
      await _files.deleteManagedPhoto(previousPath);
    }
  }

  @override
  Future<void> replaceGeneratedFamily(
    String patientId,
    List<FamilyMember> members,
  ) async {
    await _auth.requirePatientAccess(patientId);
    final List<FamilyMember> existing = _membersByPatient.putIfAbsent(
      patientId,
      () => <FamilyMember>[],
    );
    existing.removeWhere(
      (FamilyMember member) => member.id.startsWith('generated_'),
    );
    existing.addAll(members.where((FamilyMember member) {
      if (member.patientId != patientId) {
        throw ArgumentError('Generated family member belongs to another patient.');
      }
      return true;
    }));
  }

  @override
  Future<int> cleanupOrphanedPhotos({
    Set<String> referencedPaths = const <String>{},
  }) async {
    final Set<String> referenced = <String>{
      ...referencedPaths,
      for (final members in _membersByPatient.values)
        for (final member in members)
          if (member.photoStoragePath != null && member.photoStoragePath!.isNotEmpty)
            member.photoStoragePath!,
    };
    return _files.cleanupOrphanedPhotos(referenced);
  }

  @override
  Future<void> deleteFamilyMember(String patientId, String memberId) async {
    await _auth.requirePatientAccess(patientId);
    final List<FamilyMember> members =
        _membersByPatient[patientId] ?? const <FamilyMember>[];
    FamilyMember? existing;
    for (final FamilyMember member in members) {
      if (member.id == memberId) {
        existing = member;
        break;
      }
    }
    _membersByPatient[patientId]?.removeWhere(
      (FamilyMember member) => member.id == memberId,
    );
    await _files.deleteManagedPhoto(existing?.photoStoragePath);
  }

  @override
  Future<FamilyMember?> getFamilyMember(
    String patientId,
    String memberId,
  ) async {
    await _auth.requirePatientAccess(patientId);
    final List<FamilyMember> members =
        _membersByPatient[patientId] ?? const <FamilyMember>[];
    for (final FamilyMember member in members) {
      if (member.id == memberId) return member;
    }
    return null;
  }

  List<FamilyMember> _sortedMembers(String patientId) {
    final List<FamilyMember> members = List<FamilyMember>.of(
      _membersByPatient[patientId] ?? const <FamilyMember>[],
    );
    members.sort((FamilyMember a, FamilyMember b) => a.name.compareTo(b.name));
    return members;
  }
}
