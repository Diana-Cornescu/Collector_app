import 'package:collector/data/app_database.dart';
import 'package:collector/data/drift_database_status_data_access.dart';
import 'package:collector/domain/database_status.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reports ready with the schema version', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final status = await DriftDatabaseStatusDataAccess(db).check();

    expect(status, isA<DatabaseReady>());
    expect((status as DatabaseReady).schemaVersion, 2);
  });

  test('reports a failure, with the cause, when it cannot open', () async {
    final db = AppDatabase(
      LazyDatabase(() => throw StateError('storage unavailable')),
    );

    final status = await DriftDatabaseStatusDataAccess(db).check();

    expect(status, isA<DatabaseFailed>());
    expect((status as DatabaseFailed).cause, contains('storage unavailable'));
  });
}
