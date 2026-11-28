import 'package:dementia_care/data/local/app_database.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a fresh database opens at v4 with the profile table', () async {
    final AppDatabase database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    expect(database.schemaVersion, 4);
    final List<QueryRow> tables = await database
        .customSelect(
          'SELECT name FROM sqlite_master WHERE type = ?',
          variables: <Variable<Object>>[Variable<String>('table')],
        )
        .get();
    expect(
      tables.map((QueryRow row) => row.data['name']),
      contains('profile_rows'),
    );
    expect(
      tables.map((QueryRow row) => row.data['name']),
      contains('game_session_rows'),
    );
    expect(
      tables.map((QueryRow row) => row.data['name']),
      contains('reminiscence_rows'),
    );
    expect(tables.length, greaterThanOrEqualTo(9));
  });

  test('upgrade and downgrade hooks are installed', () async {
    final AppDatabase database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final MigrationStrategy strategy = database.migration;
    expect(strategy.onCreate, isNotNull);
    expect(strategy.onUpgrade, isNotNull);
  });

  test('deleting a profile removes every row owned by it', () async {
    final AppDatabase database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final SampleData sample = SampleData.create(now: DateTime(2026, 5, 20));
    await database.seedIfEmpty(sample);
    await database
        .into(database.profileRows)
        .insert(
          ProfileRowsCompanion.insert(
            id: samplePatientMeeraId,
            name: 'Meera',
            age: 79,
            gender: 'female',
            createdAt: DateTime(2026),
          ),
        );

    await database.batch((Batch batch) {
      batch.insert(
        database.reminiscenceRows,
        ReminiscenceRowsCompanion.insert(
          id: 'memory_meera',
          patientId: samplePatientMeeraId,
          imagePath: '/photos/meera.jpg',
          caption: 'Meera in the garden',
        ),
      );
      batch.insert(
        database.reminiscenceRows,
        ReminiscenceRowsCompanion.insert(
          id: 'memory_ravi',
          patientId: samplePatientRaviId,
          imagePath: '/photos/ravi.jpg',
          caption: 'Ravi at the fair',
        ),
      );
    });

    await (database.delete(database.profileRows)
          ..where((ProfileRows table) => table.id.equals(samplePatientMeeraId)))
        .go();

    Future<int> owned(
      String table,
      String column, [
      String patientId = samplePatientMeeraId,
    ]) async {
      final QueryRow row = await database.customSelect(
        'SELECT COUNT(*) AS count FROM $table WHERE $column = ?',
        variables: <Variable<Object>>[Variable<String>(patientId)],
      ).getSingle();
      return row.data['count'] as int;
    }

    expect(await owned('profile_rows', 'id'), 0);
    expect(await owned('patient_rows', 'id'), 0);
    expect(await owned('game_session_rows', 'patient_id'), 0);
    expect(await owned('family_member_rows', 'patient_id'), 0);
    expect(await owned('care_settings_rows', 'patient_id'), 0);
    expect(await owned('observation_rows', 'patient_id'), 0);
    expect(await owned('alert_rows', 'patient_id'), 0);
    expect(await owned('reminiscence_rows', 'patient_id'), 0);
    expect(await owned('patient_assignments', 'patient_id'), 0);

    // Other patients' rows are untouched.
    expect(
      await owned('reminiscence_rows', 'patient_id', samplePatientRaviId),
      1,
    );
    expect(await database.select(database.patientRows).get(), hasLength(2));
  });
}
