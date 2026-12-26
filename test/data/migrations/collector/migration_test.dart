import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:collector/data/app_database.dart';
import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/shortlist.dart';
import 'package:collector/domain/strategy.dart';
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

  for (final version in [2, 3, 4, 5, 6, 7, 8]) {
    test(
      'everything but the draft survives the upgrade from $version',
      () async {
        final schema = await verifier.schemaAt(version);
        final old = schema.rawDatabase;
        old.execute(
          'INSERT INTO todos '
          '(id, title, due_date, priority, created_at, last_edited_at) '
          "VALUES ('a', 'Buy milk', '2026-12-28', 2, "
          "'2026-12-25T10:30:00.123Z', '2026-12-26T00:00:00.000Z')",
        );
        if (version < 4) {
          old.execute("INSERT INTO draft_capture (title) VALUES ('Buy mi')");
        }
        if (version >= 3) {
          old.execute(
            'INSERT INTO goals (id, title, snooze, created_at, last_edited_at) '
            "VALUES ('g', 'Get a job', 1, "
            "'2026-12-25T10:30:00.123Z', '2026-12-26T00:00:00.000Z')",
          );
          old.execute(
            'INSERT INTO strategies (id, goal_id, title, status, outcome, '
            'outcome_detail, archived, created_at, last_edited_at) '
            "VALUES ('s', 'g', 'Ask friends', 'closed', 'worked', 'Call', 1, "
            "'2026-12-25T10:30:00.123Z', '2026-12-26T00:00:00.000Z')",
          );
        }
        if (version >= 5) {
          old.execute(
            'INSERT INTO projects '
            '(id, goal_id, title, end_date, created_at, last_edited_at) '
            "VALUES ('p', 'g', 'Paint the hallway', '2027-01-31', "
            "'2026-12-25T10:30:00.123Z', '2026-12-26T00:00:00.000Z')",
          );
          old.execute(
            'INSERT INTO subtasks (id, project_id, title, done, archived, '
            'created_at, last_edited_at) '
            "VALUES ('t', 'p', 'Buy paint', 1, 1, "
            "'2026-12-25T10:30:00.123Z', '2026-12-26T00:00:00.000Z')",
          );
        }
        if (version >= 6) {
          old.execute(
            'INSERT INTO routines '
            '(id, title, last_done, created_at, last_edited_at) '
            "VALUES ('r', 'Do the laundry', '2026-12-24T18:05:00.007Z', "
            "'2026-12-25T10:30:00.123Z', '2026-12-26T00:00:00.000Z')",
          );
        }

        if (version >= 7) {
          for (final table in ['todos', 'goals', 'projects', 'routines']) {
            old.execute('UPDATE $table SET pinned = 1');
          }
          old.execute("INSERT INTO settings VALUES ('max_pins', '6')");
        }
        if (version >= 8) {
          old.execute(
            'INSERT INTO shortlist VALUES '
            "('todo', 'a', 7, '2026-12-25T10:30:00.123Z', NULL)",
          );
        }

        final db = AppDatabase(schema.newConnection());
        await verifier.migrateAndValidate(db, db.schemaVersion);
        final pinned = version >= 7;
        final todo = await db.select(db.todos).getSingle();
        expect(todo.title, 'Buy milk');
        expect(todo.dueDate, Day(2026, 12, 28));
        expect(todo.priority, Priority.twoFlags);
        expect(todo.lastEditedAt, DateTime.utc(2026, 12, 26));
        expect(todo.pinned, pinned);
        if (version >= 3) {
          final goal = await db.select(db.goals).getSingle();
          expect((goal.title, goal.snooze), ('Get a job', true));
          expect(goal.pinned, pinned);
          final strategy = await db.select(db.strategies).getSingle();
          expect((strategy.goalId, strategy.title), ('g', 'Ask friends'));
          expect(strategy.status, StrategyStatus.closed);
          expect(strategy.outcome, StrategyOutcome.worked);
          expect((strategy.outcomeDetail, strategy.archived), ('Call', true));
        }
        if (version >= 5) {
          final project = await db.select(db.projects).getSingle();
          expect((project.goalId, project.title), ('g', 'Paint the hallway'));
          expect(project.endDate, Day(2027, 1, 31));
          expect(project.pinned, pinned);
          final subtask = await db.select(db.subtasks).getSingle();
          expect((subtask.projectId, subtask.title), ('p', 'Buy paint'));
          expect((subtask.done, subtask.archived), (true, true));
        }
        if (version >= 6) {
          final routine = await db.select(db.routines).getSingle();
          expect(routine.title, 'Do the laundry');
          expect(routine.lastDone, DateTime.utc(2026, 12, 24, 18, 5, 0, 7));
          expect(routine.pinned, pinned);
        }
        expect(
          [
            for (final row in await db.select(db.settings).get())
              (row.name, row.value),
          ],
          [if (version >= 7) ('max_pins', '6')],
        );
        expect(
          [
            for (final row in await db.select(db.shortlist).get())
              (row.itemType, row.itemId, row.decayOverride),
          ],
          [if (version >= 8) (ShortlistType.todo, 'a', 7)],
        );
        expect(await db.select(db.notes).get(), isEmpty);
        await db.close();
      },
    );
  }
}
