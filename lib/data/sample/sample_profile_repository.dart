import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/data/models/user_profile.dart';
import 'package:dementia_care/data/repositories/profile_repository.dart';
import 'package:dementia_care/data/sample/sample_data.dart';

/// In-memory profile for widget tests and the bundled sample dataset.
class SampleProfileRepository implements ProfileRepository {
  SampleProfileRepository(this._data, this._profile);

  final SampleData _data;
  UserProfile? _profile;

  @override
  Future<UserProfile?> getProfile() async => _profile;

  @override
  Stream<UserProfile?> watchProfile() async* {
    yield _profile;
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    _profile = profile;
    final int index = _data.patients.indexWhere(
      (Patient patient) => patient.id == profile.id,
    );
    final Patient patient = Patient(
      id: profile.id,
      name: profile.name,
      dateOfBirth: index >= 0
          ? _data.patients[index].dateOfBirth
          : DateTime(
              profile.createdAt.year - profile.age,
              profile.createdAt.month,
              profile.createdAt.day,
            ),
    );
    if (index >= 0) {
      _data.patients[index] = patient;
    } else {
      _data.patients.add(patient);
    }
  }

  @override
  Future<void> deleteProfile(String profileId) async {
    if (_profile?.id != profileId) {
      return;
    }
    _profile = null;
    _data.patients.removeWhere((Patient patient) => patient.id == profileId);
    _data.familyMembersByPatient.remove(profileId);
  }
}
