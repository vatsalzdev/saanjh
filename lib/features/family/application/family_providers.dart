import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final familyMembersProvider = StreamProvider.family<List<FamilyMember>, String>(
  (ref, patientId) async* {
    try {
      yield* ref.watch(familyRepositoryProvider).watchFamilyMembers(patientId);
    } on UnauthorizedDataAccessException {
      yield const <FamilyMember>[];
    }
  },
);
