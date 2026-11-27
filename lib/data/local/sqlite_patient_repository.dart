import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/data/models/user_role.dart';
import 'package:dementia_care/data/repositories/patient_repository.dart';
import 'package:drift/drift.dart';

class SqlitePatientRepository implements PatientRepository {
  SqlitePatientRepository(this._db, this._auth);

  final AppDatabase _db;
  final DataAuthorizer _auth;

  @override
  Future<Patient?> getPatient(String patientId) async {
    await _auth.requirePatientAccess(patientId);
    final PatientRow? row = await (_db.select(
      _db.patientRows,
    )..where((PatientRows table) => table.id.equals(patientId))).getSingleOrNull();
    return row?.toModel();
  }

  @override
  Future<List<Patient>> getPatientsForCaregiver(String caregiverId) async {
    final DataActor actor = _auth.requireActor();
    if (actor.isPatient || actor.userId != caregiverId || actor.role != UserRole.caregiver) {
      throw UnauthorizedDataAccessException('Caregiver access denied.');
    }
    return _patientsFor(caregiverId, UserRole.caregiver);
  }

  @override
  Future<List<Patient>> getPatientsForDoctor(String doctorId) async {
    final DataActor actor = _auth.requireActor();
    if (actor.isPatient || actor.userId != doctorId || actor.role != UserRole.doctor) {
      throw UnauthorizedDataAccessException('Doctor access denied.');
    }
    return _patientsFor(doctorId, UserRole.doctor);
  }

  @override
  Stream<List<Patient>> watchPatientsForCaregiver(String caregiverId) async* {
    final DataActor actor = _auth.requireActor();
    if (actor.isPatient || actor.userId != caregiverId || actor.role != UserRole.caregiver) {
      throw UnauthorizedDataAccessException('Caregiver access denied.');
    }
    await for (final List<Patient> patients
        in _watchPatientsFor(caregiverId, UserRole.caregiver)) {
      final DataActor current = _auth.requireActor();
      if (current.isPatient ||
          current.userId != caregiverId ||
          current.role != UserRole.caregiver) {
        throw UnauthorizedDataAccessException('Caregiver access denied.');
      }
      yield patients;
    }
  }

  @override
  Stream<List<Patient>> watchPatientsForDoctor(String doctorId) async* {
    final DataActor actor = _auth.requireActor();
    if (actor.isPatient || actor.userId != doctorId || actor.role != UserRole.doctor) {
      throw UnauthorizedDataAccessException('Doctor access denied.');
    }
    await for (final List<Patient> patients
        in _watchPatientsFor(doctorId, UserRole.doctor)) {
      final DataActor current = _auth.requireActor();
      if (current.isPatient ||
          current.userId != doctorId ||
          current.role != UserRole.doctor) {
        throw UnauthorizedDataAccessException('Doctor access denied.');
      }
      yield patients;
    }
  }

  Future<List<Patient>> _patientsFor(String userId, UserRole role) async {
    final JoinedSelectStatement<HasResultSet, dynamic> query =
        _joinedQuery(userId, role);
    final List<TypedResult> rows = await query.get();
    return <Patient>[
      for (final TypedResult row in rows)
        row.readTable(_db.patientRows).toModel(),
    ];
  }

  Stream<List<Patient>> _watchPatientsFor(String userId, UserRole role) {
    return _joinedQuery(userId, role).watch().map(
      (List<TypedResult> rows) => <Patient>[
        for (final TypedResult row in rows)
          row.readTable(_db.patientRows).toModel(),
      ],
    );
  }

  JoinedSelectStatement<HasResultSet, dynamic> _joinedQuery(
    String userId,
    UserRole role,
  ) {
    final JoinedSelectStatement<HasResultSet, dynamic> query =
        _db.select(_db.patientRows).join(<Join<HasResultSet, dynamic>>[
          innerJoin(
            _db.patientAssignments,
            _db.patientAssignments.patientId.equalsExp(_db.patientRows.id),
          ),
        ]);
    query
      ..where(
        _db.patientAssignments.userId.equals(userId) &
            _db.patientAssignments.role.equals(role.id),
      )
      ..orderBy(<OrderingTerm>[
        OrderingTerm.asc(_db.patientRows.name),
      ]);
    return query;
  }
}
