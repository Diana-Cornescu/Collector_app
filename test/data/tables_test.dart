import 'package:collector/data/app_database.dart';
import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  // Plain SQL, so these check the database itself and not the Dart code.
  Future<void> insertTodo([Map<String, String> changes = const {}]) {
    final values = {
      'id': "'a'",
      'title': "'Buy milk'",
      'created_at': "'2026-12-25T10:30:00.123Z'",
      'last_edited_at': "'2026-12-25T10:30:00.123Z'",
      ...changes,
    };
    return db.customStatement(
      'INSERT INTO todos (${values.keys.join(', ')}) '
      'VALUES (${values.values.join(', ')})',
    );
  }

  Future<Map<String, Object?>> only(String table) async =>
      (await db.customSelect('SELECT * FROM $table').getSingle()).data;

  final refused = throwsA(isA<SqliteException>());

  group('todos', () {
    test('starts open, with no flags or due date', () async {
      await insertTodo();
      final row = await only('todos');
      expect(row['done'], 0);
      expect(row['archived'], 0);
      expect(row['priority'], 0);
      expect(row['due_date'], isNull);
    });

    test('stores dates, times and flags in a readable form', () async {
      await db
          .into(db.todos)
          .insert(
            TodosCompanion.insert(
              id: 'a',
              title: 'Buy milk',
              dueDate: Value(Day(2026, 12, 28)),
              priority: const Value(Priority.twoFlags),
              createdAt: DateTime.utc(2026, 12, 25, 10, 30, 0, 123),
              lastEditedAt: DateTime.utc(2026, 12, 26),
            ),
          );
      expect(await only('todos'), {
        'id': 'a',
        'title': 'Buy milk',
        'done': 0,
        'due_date': '2026-12-28',
        'priority': 2,
        'archived': 0,
        'created_at': '2026-12-25T10:30:00.123Z',
        'last_edited_at': '2026-12-26T00:00:00.000Z',
      });
      final row = await db.select(db.todos).getSingle();
      expect(row.dueDate, Day(2026, 12, 28));
      expect(row.priority, Priority.twoFlags);
      expect(row.createdAt, DateTime.utc(2026, 12, 25, 10, 30, 0, 123));
    });

    test('accepts 0, 1 and 2 flags and nothing else', () async {
      for (final flags in [0, 1, 2]) {
        await insertTodo({'id': "'$flags'", 'priority': '$flags'});
      }
      for (final flags in ['-1', '3', 'NULL', "'high'"]) {
        await expectLater(
          insertTodo({'priority': flags}),
          refused,
          reason: flags,
        );
      }
    });

    test('refuses an empty title', () async {
      for (final title in ["''", "'   '", 'NULL']) {
        await expectLater(insertTodo({'title': title}), refused, reason: title);
      }
    });

    test('refuses a done to-do that is not archived', () async {
      await expectLater(insertTodo({'done': '1'}), refused);
      await insertTodo({'done': '1', 'archived': '1'});
      await expectLater(
        db.customStatement('UPDATE todos SET archived = 0'),
        refused,
      );
      await insertTodo({'id': "'b'", 'archived': '1'});
    });

    test('refuses a due date that is not a real YYYY-MM-DD date', () async {
      for (final date in ["'soon'", "'2026-02-30'", "'2026-12-28T10:00Z'"]) {
        await expectLater(
          insertTodo({'due_date': date}),
          refused,
          reason: date,
        );
      }
    });

    test('refuses a missing or repeated id', () async {
      await insertTodo();
      await expectLater(insertTodo(), refused);
      await expectLater(insertTodo({'id': 'NULL'}), refused);
    });
  });

  group('capture_draft', () {
    test('holds a title, flags and a date', () async {
      await db
          .into(db.captureDrafts)
          .insert(
            CaptureDraftsCompanion.insert(
              title: const Value('Buy mi'),
              priority: const Value(Priority.oneFlag),
              dueDate: Value(Day(2026, 12, 28)),
            ),
          );
      expect(await only('capture_draft'), {
        'id': 1,
        'title': 'Buy mi',
        'priority': 1,
        'due_date': '2026-12-28',
      });
    });

    test('allows an empty title, because flags can be picked first', () async {
      await db.customStatement('INSERT INTO capture_draft DEFAULT VALUES');
      expect((await only('capture_draft'))['title'], '');
    });

    test('refuses a second row', () async {
      await db.customStatement('INSERT INTO capture_draft DEFAULT VALUES');
      for (final id in [1, 2]) {
        await expectLater(
          db.customStatement('INSERT INTO capture_draft (id) VALUES ($id)'),
          refused,
        );
      }
    });

    test('refuses invalid flags', () async {
      await expectLater(
        db.customStatement('INSERT INTO capture_draft (priority) VALUES (3)'),
        refused,
      );
    });
  });
}
