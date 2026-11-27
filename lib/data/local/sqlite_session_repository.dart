import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/repositories/session_repository.dart';
import 'package:dementia_care/features/games/domain/sync_status.dart';
import 'package:drift/drift.dart';

class SqliteSessionRepository implements SessionRepository {
  SqliteSessionRepository(this._db, this._auth);

  final AppDatabase _db;
  final DataAuthorizer _auth;

  @override
  Future<void> saveSession(GameSession session) async {
    final actor = await _auth.requirePatientAccess(session.patientId, write: true);
    if (actor.isPatient && actor.patientId != session.patientId) {
      throw UnauthorizedDataAccessException('Patient access denied.');
    }
    // Authorize against the stored owner before upserting by caller ID.
    final GameSessionRow? stored = await (_db.select(_db.gameSessionRows)
          ..where(
            (GameSessionRows table) => table.sessionId.equals(session.sessionId),
          ))
        .getSingleOrNull();
    if (stored != null && stored.patientId != session.patientId) {
      throw UnauthorizedDataAccessException('Session belongs to another patient.');
    }
    await _db.into(_db.gameSessionRows).insertOnConflictUpdate(
          _companion(session).copyWith(
            patientId: Value<String>(stored?.patientId ?? session.patientId),
          ),
        );
  }

  @override
  Future<List<GameSession>> getSessionsForPatient(
    String patientId, {
    DateTime? from,
    DateTime? to,
  }) async {
    await _auth.requirePatientAccess(patientId);
    final List<GameSessionRow> rows = await _query(
      patientId,
      from: from,
      to: to,
    ).get();
    return rows.map((GameSessionRow row) => row.toModel()).toList();
  }

  @override
  Stream<List<GameSession>> watchSessionsForPatient(
    String patientId, {
    DateTime? from,
    DateTime? to,
  }) async* {
    await _auth.requirePatientAccess(patientId);
    await for (final List<GameSessionRow> rows
        in _query(patientId, from: from, to: to).watch()) {
      await _auth.requirePatientAccess(patientId);
      yield rows.map((GameSessionRow row) => row.toModel()).toList();
    }
  }

  @override
  Future<GameSession?> getLastSession(String patientId) async {
    final List<GameSession> sessions = await getSessionsForPatient(patientId);
    return sessions.isEmpty ? null : sessions.first;
  }

  @override
  Future<List<GameSession>> getPendingSessions() async {
    final actor = _auth.requireActor();
    if (actor.isPatient || actor.role == null) {
      throw UnauthorizedDataAccessException('Only staff can access sync queue.');
    }
    final List<GameSessionRow> rows =
        await (_db.select(_db.gameSessionRows)..where(
              (GameSessionRows table) =>
                  table.syncStatus.equals(SyncStatus.pending.id) |
                  table.syncStatus.equals(SyncStatus.failed.id),
            ))
            .get();
    final List<GameSession> sessions = <GameSession>[];
    for (final row in rows) {
      try {
        await _auth.requirePatientAccess(row.patientId);
        sessions.add(row.toModel());
      } on UnauthorizedDataAccessException {
        // Skip sessions not assigned to this actor.
      }
    }
    return sessions;
  }

  @override
  Future<void> markSynced(String sessionId) async {
    await _authorizeSessionMutation(sessionId);
    await _setStatus(sessionId, SyncStatus.synced);
  }

  @override
  Future<void> markSyncFailed(String sessionId) async {
    await _authorizeSessionMutation(sessionId);
    await _setStatus(sessionId, SyncStatus.failed);
  }

  Future<void> _authorizeSessionMutation(String sessionId) async {
    final row = await (_db.select(_db.gameSessionRows)
          ..where((GameSessionRows t) => t.sessionId.equals(sessionId)))
        .getSingleOrNull();
    if (row == null) return;
    await _auth.requirePatientAccess(row.patientId, write: true);
  }

  Future<void> _setStatus(String sessionId, SyncStatus status) async {
    await (_db.update(_db.gameSessionRows)..where(
          (GameSessionRows table) => table.sessionId.equals(sessionId),
        ))
        .write(GameSessionRowsCompanion(syncStatus: Value<String>(status.id)));
  }

  SimpleSelectStatement<GameSessionRows, GameSessionRow> _query(
    String patientId, {
    DateTime? from,
    DateTime? to,
  }) {
    final SimpleSelectStatement<GameSessionRows, GameSessionRow> query =
        _db.select(_db.gameSessionRows);
    query.where((GameSessionRows table) {
      Expression<bool> predicate = table.patientId.equals(patientId);
      if (from != null) {
        predicate = predicate & table.startTime.isBiggerOrEqualValue(from);
      }
      if (to != null) {
        predicate = predicate & table.startTime.isSmallerOrEqualValue(to);
      }
      return predicate;
    });
    query.orderBy(<OrderClauseGenerator<GameSessionRows>>[
      (GameSessionRows table) => OrderingTerm.desc(table.startTime),
    ]);
    return query;
  }

  GameSessionRowsCompanion _companion(GameSession session) {
    return GameSessionRowsCompanion.insert(
      sessionId: session.sessionId,
      patientId: session.patientId,
      gameType: session.gameType.id,
      startTime: session.startTime,
      endTime: Value<DateTime?>(session.endTime),
      durationSeconds: session.durationSeconds,
      difficulty: session.difficulty.id,
      totalQuestions: session.totalQuestions,
      firstAttemptCorrect: session.firstAttemptCorrect,
      incorrectAttempts: session.incorrectAttempts,
      hintsUsed: session.hintsUsed,
      completionStatus: session.completionStatus.id,
      syncStatus: session.syncStatus.id,
      schemaVersion: Value<int>(session.schemaVersion),
    );
  }
}
