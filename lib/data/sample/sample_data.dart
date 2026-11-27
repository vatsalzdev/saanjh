import 'package:dementia_care/data/models/alert_record.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/family_display_mode.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/models/observation.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/data/models/photo_consent.dart';
import 'package:dementia_care/data/models/relationship.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/sync_status.dart';

const String sampleCaregiverId = 'caregiver_anita';
const String sampleCaregiverName = 'Anita Sharma';
const String sampleDoctorId = 'doctor_rao';
const String sampleDoctorName = 'Dr. Rao';
const String samplePatientMeeraId = 'patient_meera';
const String samplePatientRaviId = 'patient_ravi';
const String samplePatientKamlaId = 'patient_kamla';

/// Deterministic demo data. Every screen that uses it shows a "Demo data"
/// label. Dates are relative to [now] so charts always look current.
class SampleData {
  const SampleData({
    required this.patients,
    required this.familyMembersByPatient,
    required this.sessions,
    required this.observations,
    required this.alerts,
    required this.settingsByPatient,
    required this.caregiverAssignments,
    required this.doctorAssignments,
  });

  factory SampleData.create({DateTime? now}) {
    final DateTime reference = now ?? DateTime.now();
    final DateTime consentDate = reference.subtract(const Duration(days: 45));

    PhotoConsent consentOn(DateTime date) {
      return PhotoConsent(
        recordedAt: date,
        recordedByName: sampleCaregiverName,
        patientOrGuardianConfirmed: true,
        personPicturedConfirmed: true,
      );
    }

    final List<Patient> patients = <Patient>[
      Patient(
        id: samplePatientMeeraId,
        name: 'Meera Sharma',
        dateOfBirth: DateTime(1947, 4, 12),
        primaryCaregiverName: sampleCaregiverName,
        primaryDoctorName: sampleDoctorName,
      ),
      Patient(
        id: samplePatientRaviId,
        name: 'Ravi Verma',
        dateOfBirth: DateTime(1943, 9, 3),
        primaryCaregiverName: sampleCaregiverName,
        primaryDoctorName: sampleDoctorName,
      ),
      Patient(
        id: samplePatientKamlaId,
        name: 'Kamla Iyer',
        dateOfBirth: DateTime(1950, 1, 20),
        primaryCaregiverName: 'Other caregiver',
        primaryDoctorName: 'Dr. Menon',
      ),
    ];

    final Map<String, List<FamilyMember>> familyMembers =
        <String, List<FamilyMember>>{
          samplePatientMeeraId: <FamilyMember>[
            FamilyMember(
              id: 'family_priya',
              patientId: samplePatientMeeraId,
              name: 'Priya',
              relationship: Relationship.daughter,
              photoAssetPath: 'assets/images/family/demo_priya.png',
              consent: consentOn(consentDate),
            ),
            FamilyMember(
              id: 'family_arjun',
              patientId: samplePatientMeeraId,
              name: 'Arjun',
              relationship: Relationship.son,
              photoAssetPath: 'assets/images/family/demo_arjun.png',
              consent: consentOn(consentDate),
            ),
            FamilyMember(
              id: 'family_sunita',
              patientId: samplePatientMeeraId,
              name: 'Sunita',
              relationship: Relationship.sibling,
              photoAssetPath: 'assets/images/family/demo_sunita.png',
              consent: consentOn(consentDate),
            ),
            FamilyMember(
              id: 'family_ramesh',
              patientId: samplePatientMeeraId,
              name: 'Ramesh',
              relationship: Relationship.spouse,
              photoAssetPath: 'assets/images/family/demo_ramesh.png',
              isActive: false,
              consent: consentOn(consentDate),
            ),
          ],
          samplePatientRaviId: <FamilyMember>[
            FamilyMember(
              id: 'family_kavita',
              patientId: samplePatientRaviId,
              name: 'Kavita',
              relationship: Relationship.daughter,
              photoAssetPath: 'assets/images/family/demo_priya.png',
              consent: consentOn(consentDate),
            ),
            FamilyMember(
              id: 'family_mohan',
              patientId: samplePatientRaviId,
              name: 'Mohan',
              relationship: Relationship.son,
              photoAssetPath: 'assets/images/family/demo_arjun.png',
              consent: consentOn(consentDate),
            ),
          ],
          samplePatientKamlaId: const <FamilyMember>[],
        };

    final List<GameSession> sessions = <GameSession>[
      _session(
        now: reference,
        id: 'demo_session_01',
        patientId: samplePatientMeeraId,
        gameType: GameType.memoryRecall,
        daysAgo: 1,
        hour: 10,
        difficulty: Difficulty.easy,
        totalQuestions: 5,
        correct: 4,
        incorrect: 2,
        hints: 1,
        status: CompletionStatus.completed,
        durationSeconds: 186,
      ),
      _session(
        now: reference,
        id: 'demo_session_02',
        patientId: samplePatientMeeraId,
        gameType: GameType.whoIsThis,
        daysAgo: 2,
        hour: 17,
        difficulty: Difficulty.easy,
        totalQuestions: 5,
        correct: 3,
        incorrect: 2,
        hints: 2,
        status: CompletionStatus.completed,
        durationSeconds: 214,
      ),
      _session(
        now: reference,
        id: 'demo_session_03',
        patientId: samplePatientMeeraId,
        gameType: GameType.whatsMissing,
        daysAgo: 3,
        hour: 11,
        difficulty: Difficulty.easy,
        totalQuestions: 5,
        correct: 4,
        incorrect: 1,
        hints: 0,
        status: CompletionStatus.completed,
        durationSeconds: 162,
      ),
      _session(
        now: reference,
        id: 'demo_session_04',
        patientId: samplePatientMeeraId,
        gameType: GameType.whereDoesItBelong,
        daysAgo: 5,
        hour: 16,
        difficulty: Difficulty.easy,
        totalQuestions: 8,
        correct: 6,
        incorrect: 3,
        hints: 1,
        status: CompletionStatus.completed,
        durationSeconds: 302,
      ),
      _session(
        now: reference,
        id: 'demo_session_05',
        patientId: samplePatientMeeraId,
        gameType: GameType.memoryRecall,
        daysAgo: 6,
        hour: 9,
        difficulty: Difficulty.easy,
        totalQuestions: 5,
        correct: 2,
        incorrect: 4,
        hints: 2,
        status: CompletionStatus.exitedEarly,
        durationSeconds: 118,
      ),
      _session(
        now: reference,
        id: 'demo_session_06',
        patientId: samplePatientMeeraId,
        gameType: GameType.whoIsThis,
        daysAgo: 8,
        hour: 18,
        difficulty: Difficulty.easy,
        totalQuestions: 5,
        correct: 4,
        incorrect: 1,
        hints: 0,
        status: CompletionStatus.completed,
        durationSeconds: 190,
      ),
      _session(
        now: reference,
        id: 'demo_session_07',
        patientId: samplePatientMeeraId,
        gameType: GameType.whatsMissing,
        daysAgo: 10,
        hour: 10,
        difficulty: Difficulty.easy,
        totalQuestions: 5,
        correct: 3,
        incorrect: 2,
        hints: 1,
        status: CompletionStatus.completed,
        durationSeconds: 201,
      ),
      _session(
        now: reference,
        id: 'demo_session_08',
        patientId: samplePatientMeeraId,
        gameType: GameType.whereDoesItBelong,
        daysAgo: 13,
        hour: 15,
        difficulty: Difficulty.easy,
        totalQuestions: 8,
        correct: 5,
        incorrect: 3,
        hints: 2,
        status: CompletionStatus.completed,
        durationSeconds: 326,
      ),
      _session(
        now: reference,
        id: 'demo_session_09',
        patientId: samplePatientMeeraId,
        gameType: GameType.memoryRecall,
        daysAgo: 18,
        hour: 11,
        difficulty: Difficulty.easy,
        totalQuestions: 5,
        correct: 4,
        incorrect: 1,
        hints: 0,
        status: CompletionStatus.completed,
        durationSeconds: 174,
      ),
      _session(
        now: reference,
        id: 'demo_session_10',
        patientId: samplePatientMeeraId,
        gameType: GameType.whoIsThis,
        daysAgo: 22,
        hour: 17,
        difficulty: Difficulty.easy,
        totalQuestions: 5,
        correct: 2,
        incorrect: 3,
        hints: 2,
        status: CompletionStatus.exitedEarly,
        durationSeconds: 141,
      ),
      _session(
        now: reference,
        id: 'demo_session_11',
        patientId: samplePatientRaviId,
        gameType: GameType.whatsMissing,
        daysAgo: 12,
        hour: 10,
        difficulty: Difficulty.medium,
        totalQuestions: 5,
        correct: 3,
        incorrect: 2,
        hints: 1,
        status: CompletionStatus.completed,
        durationSeconds: 224,
      ),
      _session(
        now: reference,
        id: 'demo_session_12',
        patientId: samplePatientRaviId,
        gameType: GameType.whereDoesItBelong,
        daysAgo: 25,
        hour: 16,
        difficulty: Difficulty.medium,
        totalQuestions: 8,
        correct: 5,
        incorrect: 4,
        hints: 2,
        status: CompletionStatus.completed,
        durationSeconds: 344,
      ),
    ];

    final List<Observation> observations = <Observation>[
      Observation(
        id: 'demo_observation_01',
        patientId: samplePatientMeeraId,
        authorUserId: sampleCaregiverId,
        authorName: sampleCaregiverName,
        authorRole: UserRole.caregiver,
        text:
            'She enjoyed naming the fruits today and smiled at the mango picture.',
        createdAt: reference.subtract(const Duration(days: 2, hours: 3)),
      ),
      Observation(
        id: 'demo_observation_02',
        patientId: samplePatientMeeraId,
        authorUserId: sampleCaregiverId,
        authorName: sampleCaregiverName,
        authorRole: UserRole.caregiver,
        text: 'Was a little tired after two games; we stopped and had tea.',
        createdAt: reference.subtract(const Duration(days: 6, hours: 5)),
      ),
      Observation(
        id: 'demo_observation_03',
        patientId: samplePatientRaviId,
        authorUserId: sampleCaregiverId,
        authorName: sampleCaregiverName,
        authorRole: UserRole.caregiver,
        text: 'Chose the animals confidently today.',
        createdAt: reference.subtract(const Duration(days: 12, hours: 2)),
      ),
    ];

    final List<AlertRecord> alerts = <AlertRecord>[
      AlertRecord(
        id: 'demo_alert_01',
        patientId: samplePatientMeeraId,
        type: AlertType.reducedActivity,
        state: AlertState.newAlert,
        createdAt: reference.subtract(const Duration(days: 1)),
        supportingData: const <String, num>{
          'recentSessions': 4,
          'previousWeeklyAverage': 6.5,
        },
      ),
      AlertRecord(
        id: 'demo_alert_02',
        patientId: samplePatientRaviId,
        type: AlertType.noActivity,
        state: AlertState.acknowledged,
        createdAt: reference.subtract(const Duration(days: 4)),
        reviewedAt: reference.subtract(const Duration(days: 3)),
        reviewedBy: sampleCaregiverName,
        supportingData: const <String, num>{'daysWithoutSession': 12},
      ),
    ];

    final Map<String, CareSettings> settings = <String, CareSettings>{
      samplePatientMeeraId: CareSettings(
        patientId: samplePatientMeeraId,
        games: const <GameType, GameSettings>{
          GameType.memoryRecall: GameSettings(
            gameType: GameType.memoryRecall,
            difficulty: Difficulty.easy,
          ),
          GameType.whoIsThis: GameSettings(
            gameType: GameType.whoIsThis,
            difficulty: Difficulty.easy,
          ),
          GameType.whatsMissing: GameSettings(
            gameType: GameType.whatsMissing,
            difficulty: Difficulty.easy,
          ),
          GameType.whereDoesItBelong: GameSettings(
            gameType: GameType.whereDoesItBelong,
            difficulty: Difficulty.easy,
            questionsPerSession: 8,
          ),
        },
        observationSeconds: 8,
        familyDisplayMode: FamilyDisplayMode.relationship,
      ),
      samplePatientRaviId: CareSettings(
        patientId: samplePatientRaviId,
        games: const <GameType, GameSettings>{
          GameType.memoryRecall: GameSettings(
            gameType: GameType.memoryRecall,
            difficulty: Difficulty.medium,
          ),
          GameType.whoIsThis: GameSettings(
            gameType: GameType.whoIsThis,
            difficulty: Difficulty.medium,
          ),
          GameType.whatsMissing: GameSettings(
            gameType: GameType.whatsMissing,
            difficulty: Difficulty.easy,
          ),
          GameType.whereDoesItBelong: GameSettings(
            gameType: GameType.whereDoesItBelong,
            difficulty: Difficulty.medium,
            questionsPerSession: 8,
          ),
        },
        observationSeconds: 10,
        stillMode: true,
        targetSessionsPerWeek: 4,
        familyDisplayMode: FamilyDisplayMode.name,
      ),
      samplePatientKamlaId: CareSettings(
        patientId: samplePatientKamlaId,
        games: const <GameType, GameSettings>{
          GameType.memoryRecall: GameSettings(
            gameType: GameType.memoryRecall,
            difficulty: Difficulty.easy,
          ),
          GameType.whoIsThis: GameSettings(
            gameType: GameType.whoIsThis,
            difficulty: Difficulty.easy,
          ),
          GameType.whatsMissing: GameSettings(
            gameType: GameType.whatsMissing,
            difficulty: Difficulty.easy,
          ),
          GameType.whereDoesItBelong: GameSettings(
            gameType: GameType.whereDoesItBelong,
            difficulty: Difficulty.easy,
            questionsPerSession: 8,
          ),
        },
      ),
    };

    return SampleData(
      patients: patients,
      familyMembersByPatient: familyMembers,
      sessions: sessions,
      observations: observations,
      alerts: alerts,
      settingsByPatient: settings,
      caregiverAssignments: <String, List<String>>{
        sampleCaregiverId: <String>[
          samplePatientMeeraId,
          samplePatientRaviId,
        ],
        'caregiver_other': <String>[samplePatientKamlaId],
      },
      doctorAssignments: <String, List<String>>{
        sampleDoctorId: <String>[samplePatientMeeraId, samplePatientRaviId],
        'doctor_menon': <String>[samplePatientKamlaId],
      },
    );
  }

  final List<Patient> patients;
  final Map<String, List<FamilyMember>> familyMembersByPatient;
  final List<GameSession> sessions;
  final List<Observation> observations;
  final List<AlertRecord> alerts;
  final Map<String, CareSettings> settingsByPatient;
  final Map<String, List<String>> caregiverAssignments;
  final Map<String, List<String>> doctorAssignments;

  Patient? patientById(String patientId) {
    for (final Patient patient in patients) {
      if (patient.id == patientId) {
        return patient;
      }
    }
    return null;
  }

  static GameSession _session({
    required DateTime now,
    required String id,
    required String patientId,
    required GameType gameType,
    required int daysAgo,
    required int hour,
    required Difficulty difficulty,
    required int totalQuestions,
    required int correct,
    required int incorrect,
    required int hints,
    required CompletionStatus status,
    required int durationSeconds,
  }) {
    final DateTime day = DateTime(now.year, now.month, now.day, hour, 15);
    final DateTime start = day.subtract(Duration(days: daysAgo));
    return GameSession(
      sessionId: id,
      patientId: patientId,
      gameType: gameType,
      startTime: start,
      endTime: start.add(Duration(seconds: durationSeconds)),
      durationSeconds: durationSeconds,
      difficulty: difficulty,
      totalQuestions: totalQuestions,
      firstAttemptCorrect: correct,
      incorrectAttempts: incorrect,
      hintsUsed: hints,
      completionStatus: status,
      syncStatus: SyncStatus.synced,
    );
  }
}
