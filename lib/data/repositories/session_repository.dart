import 'package:dementia_care/data/models/game_session.dart';

/// Local-first session storage and the sync queue.
///
/// Saving a session must succeed with no network. A failed sync never deletes
/// local data.
abstract interface class SessionRepository {
  Future<void> saveSession(GameSession session);

  Future<List<GameSession>> getSessionsForPatient(
    String patientId, {
    DateTime? from,
    DateTime? to,
  });

  Stream<List<GameSession>> watchSessionsForPatient(
    String patientId, {
    DateTime? from,
    DateTime? to,
  });

  Future<GameSession?> getLastSession(String patientId);

  Future<List<GameSession>> getPendingSessions();

  Future<void> markSynced(String sessionId);

  Future<void> markSyncFailed(String sessionId);
}
