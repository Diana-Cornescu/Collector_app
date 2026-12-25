import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:collector/data/app_database.dart';
import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  // Upgrades every saved version to each later one, and checks that the result
  // matches the snapshot. A change to a table that already holds data also needs
  // a test that the data survives.
  group('upgrade', () {
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test('to-dos survive the upgrade from 2', () async {
    final schema = await verifier.schemaAt(2);
    schema.rawDatabase.execute(
      'INSERT INTO todos '
      '(id, title, due_date, priority, created_at, last_edited_at) '
      "VALUES ('a', 'Buy milk', '2026-12-28', 2, "
      "'2026-12-25T10:30:00.123Z', '2026-12-26T00:00:00.000Z')",
    );
    schema.rawDatabase.execute(
      "INSERT INTO draft_capture (title) VALUES ('Buy mi')",
    );

    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);
    final todo = await db.select(db.todos).getSingle();
    expect(todo.title, 'Buy milk');
    expect(todo.dueDate, Day(2026, 12, 28));
    expect(todo.priority, Priority.twoFlags);
    expect(todo.lastEditedAt, DateTime.utc(2026, 12, 26));
    final draft = await db.select(db.draftCaptures).getSingle();
    expect(draft.title, 'Buy mi');
    await db.close();
  });
}
