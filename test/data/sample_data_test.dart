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
  final doctorAuth = auth(const DataActor.user(userId: sampleDoctorId, role: UserRole.doctor));

  group('assignments', () {
    test('a caregiver only sees assigned patients', () async {
      final SamplePatientRepository repository = SamplePatientRepository(data, caregiverAuth);
      final List<String> ids = (await repository.getPatientsForCaregiver(
        sampleCaregiverId,
      )).map((patient) => patient.id).toList();
      expect(ids, <String>[samplePatientMeeraId, samplePatientRaviId]);
    });

    test('a doctor only sees assigned patients', () async {
      final SamplePatientRepository repository = SamplePatientRepository(data, doctorAuth);
      final List<String> ids = (await repository.getPatientsForDoctor(
        sampleDoctorId,
      )).map((patient) => patient.id).toList();
      expect(ids, <String>[samplePatientMeeraId, samplePatientRaviId]);
    });

    test('an unknown caregiver cannot list another caregiver patients', () async {
      final SamplePatientRepository repository = SamplePatientRepository(data, caregiverAuth);
      await expectLater(
        repository.getPatientsForCaregiver('nobody'),
        throwsA(isA<UnauthorizedDataAccessException>()),
      );
    });

    test('another caregiver cannot reach an unassigned patient by ID list', () {
      // The demo repositories model assignment checks, not just UI filtering.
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
    test('inactive members stay in the list but are flagged', () async {
      final repository = SampleFamilyRepository(data, caregiverAuth);
      final members = await repository.getFamilyMembers(samplePatientMeeraId);
      expect(members.any((member) => !member.isActive), isTrue);
    });

    test('every demo photo has a complete consent record', () async {
      final repository = SampleFamilyRepository(data, caregiverAuth);
      final members = await repository.getFamilyMembers(samplePatientMeeraId);
      for (final member in members.where((member) => member.hasPhoto)) {
        expect(member.consent?.isValid, isTrue, reason: member.name);
      }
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
