import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/repositories/session_repository.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/games/domain/sync_status.dart';

class SampleSessionRepository implements SessionRepository {
  SampleSessionRepository(SampleData data, this._auth)
    : _sessions = List<GameSession>.of(data.sessions);

  final List<GameSession> _sessions;
  final DataAuthorizer _auth;

  @override
  Future<void> saveSession(GameSession session) async {
    await _auth.requirePatientAccess(session.patientId, write: true);
    final int index = _sessions.indexWhere(
      (GameSession existing) => existing.sessionId == session.sessionId,
    );
    if (index >= 0) {
      _sessions[index] = session;
    } else {
      _sessions.add(session);
    }
  }

  @override
  Future<List<GameSession>> getSessionsForPatient(
    String patientId, {
    DateTime? from,
    DateTime? to,
  }) async {
    await _auth.requirePatientAccess(patientId);
    final List<GameSession> sessions =
        _sessions
            .where((GameSession session) {
              if (session.patientId != patientId) {
                return false;
              }
              if (from != null && session.startTime.isBefore(from)) {
                return false;
              }
              if (to != null && session.startTime.isAfter(to)) {
                return false;
              }
              return true;
            })
            .toList()
          ..sort(
            (GameSession a, GameSession b) =>
                b.startTime.compareTo(a.startTime),
          );
    return sessions;
  }

  @override
  Stream<List<GameSession>> watchSessionsForPatient(
    String patientId, {
    DateTime? from,
    DateTime? to,
  }) async* {
    yield await getSessionsForPatient(patientId, from: from, to: to);
  }

  @override
  Future<GameSession?> getLastSession(String patientId) async {
    final List<GameSession> sessions = await getSessionsForPatient(patientId);
    return sessions.isEmpty ? null : sessions.first;
  }

  @override
  Future<List<GameSession>> getPendingSessions() async {
    _auth.requireActor();
    final List<GameSession> result = <GameSession>[];
    for (final GameSession session in _sessions) {
      if (session.syncStatus != SyncStatus.pending &&
          session.syncStatus != SyncStatus.failed) {
        continue;
      }
      try {
        await _auth.requirePatientAccess(session.patientId);
        result.add(session);
      } on UnauthorizedDataAccessException {
        // Skip.
      }
    }
    return result;
  }

  @override
  Future<void> markSynced(String sessionId) async {
    await _mark(sessionId, SyncStatus.synced);
  }

  @override
  Future<void> markSyncFailed(String sessionId) async {
    await _mark(sessionId, SyncStatus.failed);
  }

  Future<void> _mark(String sessionId, SyncStatus status) async {
    final int index = _sessions.indexWhere(
      (GameSession session) => session.sessionId == sessionId,
    );
    if (index < 0) return;
    await _auth.requirePatientAccess(_sessions[index].patientId, write: true);
    _sessions[index] = _sessions[index].copyWith(syncStatus: status);
  }
}
