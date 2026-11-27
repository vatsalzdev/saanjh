import 'package:dementia_care/data/local/app_database.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fresh v1 database opens with all seven tables', () async {
    final AppDatabase database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    expect(database.schemaVersion, 1);
    final List<Map<String, dynamic>> tables = await database
        .customSelect(
          'SELECT name FROM sqlite_master WHERE type = ?',
          variables: <Variable<Object>>[Variable<String>('table')],
        )
        .get();
    expect(
      tables.map((Map<String, dynamic> row) => row['name']),
      contains('game_session_rows'),
    );
    expect(tables.length, greaterThanOrEqualTo(7));
  });

  test('upgrade and downgrade hooks are installed', () async {
    final AppDatabase database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final MigrationStrategy strategy = database.migration;
    expect(strategy.onCreate, isNotNull);
    expect(strategy.onUpgrade, isNotNull);
    expect(strategy.onDowngrade, isNotNull);
  });
}
