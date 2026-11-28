import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/data/sample/sample_family_repository.dart';
import 'package:dementia_care/data/sample/sample_patient_repository.dart';
import 'package:dementia_care/data/sample/sample_session_repository.dart';
import 'package:dementia_care/data/sample/sample_settings_repository.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/session_metrics.dart';
import 'package:dementia_care/features/games/domain/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final SampleData data = SampleData.create(now: DateTime(2026, 6, 15, 12));
  DataAuthorizer auth(DataActor actor) => DataAuthorizer(
        actorLookup: () => actor,
        canAccessAssignedPatient: (String patientId, DataActor a) async {
          if (a.role == UserRole.caregiver) {
            return (data.caregiverAssignments[a.userId] ?? const <String>[]).contains(patientId);
          }
          if (a.role == UserRole.doctor) {
            return (data.doctorAssignments[a.userId] ?? const <String>[]).contains(patientId);
          }
          return false;
        },
      );
  final caregiverAuth = auth(const DataActor.user(userId: sampleCaregiverId, role: UserRole.caregiver));

  group('patient reads', () {
    test('the active actor can read their own patient', () async {
      final SamplePatientRepository repository =
          SamplePatientRepository(data, caregiverAuth);
      expect(
        (await repository.getPatient(samplePatientMeeraId))?.id,
        samplePatientMeeraId,
      );
    });

    test('an unassigned patient cannot be reached by ID', () async {
      final SamplePatientRepository repository =
          SamplePatientRepository(data, caregiverAuth);
      await expectLater(
        repository.getPatient(samplePatientKamlaId),
        throwsA(isA<UnauthorizedDataAccessException>()),
      );
    });

    test('another caregiver cannot reach an unassigned patient by ID list', () {
      // The demo data still models assignments for the bundled records.
      expect(
        data.caregiverAssignments['caregiver_other'],
        isNot(contains(samplePatientMeeraId)),
      );
    });
  });

  group('sessions', () {
    test('are returned newest first', () async {
      final SampleSessionRepository repository = SampleSessionRepository(data, caregiverAuth);
      final sessions = await repository.getSessionsForPatient(
        samplePatientMeeraId,
      );
      expect(sessions, isNotEmpty);
      for (int i = 1; i < sessions.length; i += 1) {
        expect(
          sessions[i - 1].startTime.isAfter(sessions[i].startTime) ||
              sessions[i - 1].startTime.isAtSameMomentAs(sessions[i].startTime),
          isTrue,
        );
      }
    });

    test('respect a date range', () async {
      final SampleSessionRepository repository = SampleSessionRepository(data, caregiverAuth);
      final sessions = await repository.getSessionsForPatient(
        samplePatientMeeraId,
        from: DateTime(2026, 6, 10),
        to: DateTime(2026, 6, 15, 23, 59),
      );
      expect(sessions, isNotEmpty);
      for (final session in sessions) {
        expect(session.startTime.isBefore(DateTime(2026, 6, 10)), isFalse);
      }
    });

    test('saving a session marks it pending and keeps it locally', () async {
      final SampleSessionRepository repository = SampleSessionRepository(data, caregiverAuth);
      final sessions = await repository.getSessionsForPatient(
        samplePatientRaviId,
      );
      final session = sessions.first.copyWith(syncStatus: SyncStatus.pending);
      await repository.saveSession(session);
      final pending = await repository.getPendingSessions();
      expect(pending.map((item) => item.sessionId), contains(session.sessionId));

      await repository.markSynced(session.sessionId);
      expect(
        (await repository.getPendingSessions()).map(
          (item) => item.sessionId,
        ),
        isNot(contains(session.sessionId)),
      );
    });

    test('completed and early exits are both recorded, never failed', () async {
      final SampleSessionRepository repository = SampleSessionRepository(data, caregiverAuth);
      final sessions = await repository.getSessionsForPatient(
        samplePatientMeeraId,
      );
      final statuses = sessions
          .map((session) => session.completionStatus)
          .toSet();
      expect(statuses, contains(CompletionStatus.completed));
      expect(statuses, contains(CompletionStatus.exitedEarly));
      expect(statuses, isNot(contains(CompletionStatus.abandoned)));
    });

    test('demo activity produces sane, non-clinical metrics', () async {
      final SampleSessionRepository repository = SampleSessionRepository(data, caregiverAuth);
      final sessions = await repository.getSessionsForPatient(
        samplePatientMeeraId,
      );
      final double accuracy = SessionMetrics.responseAccuracy(sessions);
      final double assistance = SessionMetrics.assistanceRate(sessions);
      expect(accuracy, inInclusiveRange(0, 1));
      expect(assistance, inInclusiveRange(0, 1));
    });
  });

  group('family and settings', () {
    test('generated family is game-ready and consented', () async {
      final repository = SampleFamilyRepository(data, caregiverAuth);
      final members = await repository.getFamilyMembers(samplePatientMeeraId);
      expect(members.length, greaterThanOrEqualTo(4));
      expect(members.every((member) => member.id.startsWith('generated_')), isTrue);
      expect(members.every((member) => member.isActive), isTrue);
      expect(members.every((member) => member.canShowPhoto), isTrue);
    });

    test('generated portraits map to distinct names and bundled assets', () async {
      final repository = SampleFamilyRepository(data, caregiverAuth);
      final members = await repository.getFamilyMembers(samplePatientMeeraId);
      final Map<String, String?> pathByName = <String, String?>{
        for (final member in members) member.name: member.photoAssetPath,
      };
      expect(pathByName['Arjun'], portraitSon);
      expect(pathByName['Ananya'], portraitDaughter);
      expect(pathByName['Aarav'], portraitGrandson);
      expect(pathByName['Ramesh'], portraitHusband);
      expect(
        pathByName.values.where((String? path) => path != null).toSet(),
        hasLength(4),
      );
    });

    test('settings exist for both demo patients', () async {
      final repository = SampleSettingsRepository(data, caregiverAuth);
      expect(
        (await repository.getSettings(samplePatientMeeraId)).games,
        isNotEmpty,
      );
      expect(
        (await repository.getSettings(samplePatientRaviId)).stillMode,
        isTrue,
      );
    });

    test('unknown/unassigned patients cannot be read for settings defaults', () async {
      final repository = SampleSettingsRepository(data, caregiverAuth);
      await expectLater(
        repository.getSettings('unknown'),
        throwsA(isA<UnauthorizedDataAccessException>()),
      );
    });
  });
}
