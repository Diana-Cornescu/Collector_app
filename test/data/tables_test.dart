import 'package:collector/data/app_database.dart';
import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/strategy.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  // Plain SQL, so these check the database itself and not the Dart code.
  Future<void> insert(String table, Map<String, String> values) =>
      db.customStatement(
        'INSERT INTO $table (${values.keys.join(', ')}) '
        'VALUES (${values.values.join(', ')})',
      );

  const times = {
    'created_at': "'2026-12-25T10:30:00.123Z'",
    'last_edited_at': "'2026-12-25T10:30:00.123Z'",
  };

  Future<void> insertTodo([Map<String, String> changes = const {}]) => insert(
    'todos',
    {'id': "'a'", 'title': "'Buy milk'", ...times, ...changes},
  );

  Future<Map<String, Object?>> only(String table) async =>
      (await db.customSelect('SELECT * FROM $table').getSingle()).data;

  Future<void> insertGoal([Map<String, String> changes = const {}]) => insert(
    'goals',
    {'id': "'g'", 'title': "'Get a job'", ...times, ...changes},
  );

  Future<void> insertStrategy([Map<String, String> changes = const {}]) =>
      insert('strategies', {
        'id': "'s'",
        'goal_id': "'g'",
        'title': "'Ask friends'",
        ...times,
        ...changes,
      });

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

  group('goals', () {
    test('starts active', () async {
      await insertGoal();
      final row = await only('goals');
      expect(row['snooze'], 0);
      expect(row['archived'], 0);
    });

    test('refuses an empty title', () async {
      for (final title in ["''", "'   '", 'NULL']) {
        await expectLater(insertGoal({'title': title}), refused, reason: title);
      }
    });

    test('refuses a missing or repeated id', () async {
      await insertGoal();
      await expectLater(insertGoal(), refused);
      await expectLater(insertGoal({'id': 'NULL'}), refused);
    });
  });

  group('strategies', () {
    setUp(insertGoal);

    test('starts not tried, with nothing else filled in', () async {
      await insertStrategy();
      final row = await only('strategies');
      expect(row['status'], 'notTried');
      expect(row['archived'], 0);
      expect(row['priority'], 0);
      for (final column in ['outcome', 'outcome_detail', 'check_in_date']) {
        expect(row[column], isNull, reason: column);
      }
    });

    test('stores every field in a readable form', () async {
      await db
          .into(db.strategies)
          .insert(
            StrategiesCompanion.insert(
              id: 's',
              goalId: 'g',
              title: 'Ask friends',
              status: const Value(StrategyStatus.closed),
              outcome: const Value(StrategyOutcome.didNotWork),
              outcomeDetail: const Value('Too slow.\nTry again'),
              priority: const Value(Priority.twoFlags),
              checkInDate: Value(Day(2026, 12, 28)),
              archived: const Value(true),
              createdAt: DateTime.utc(2026, 12, 25, 10, 30, 0, 123),
              lastEditedAt: DateTime.utc(2026, 12, 26),
            ),
          );
      expect(await only('strategies'), {
        'id': 's',
        'goal_id': 'g',
        'title': 'Ask friends',
        'status': 'closed',
        'outcome': 'didNotWork',
        'outcome_detail': 'Too slow.\nTry again',
        'priority': 2,
        'check_in_date': '2026-12-28',
        'archived': 1,
        'created_at': '2026-12-25T10:30:00.123Z',
        'last_edited_at': '2026-12-26T00:00:00.000Z',
      });
    });

    test('accepts every status and outcome in any combination', () async {
      for (final status in StrategyStatus.values) {
        for (final outcome in [null, ...StrategyOutcome.values]) {
          await insertStrategy({
            'id': "'$status $outcome'",
            'status': "'${status.name}'",
            'outcome': outcome == null ? 'NULL' : "'${outcome.name}'",
            'archived': '1',
          });
        }
      }
    });

    test('refuses anything that is not valid', () async {
      for (final (column, value) in [
        ('id', 'NULL'),
        ('title', "'  '"),
        ('title', 'NULL'),
        ('status', "'tried'"),
        ('status', 'NULL'),
        ('outcome', "'great'"),
        ('priority', '3'),
        ('check_in_date', "'2026-02-30'"),
        ('goal_id', "'missing'"),
        ('goal_id', 'NULL'),
      ]) {
        await expectLater(
          insertStrategy({column: value}),
          refused,
          reason: '$column = $value',
        );
      }
    });

    test('refuses a closed strategy that is not archived', () async {
      await expectLater(insertStrategy({'status': "'closed'"}), refused);
      await insertStrategy({'status': "'closed'", 'archived': '1'});
      await expectLater(
        db.customStatement('UPDATE strategies SET archived = 0'),
        refused,
      );
    });

    test('are deleted with their goal, and no others', () async {
      await insertGoal({'id': "'other'"});
      await insertStrategy();
      await insertStrategy({'id': "'archived'", 'archived': '1'});
      await insertStrategy({'id': "'kept'", 'goal_id': "'other'"});
      await db.customStatement("DELETE FROM goals WHERE id = 'g'");
      expect((await only('strategies'))['id'], 'kept');
    });
  });

  group('draft_capture', () {
    test('holds a title, flags and a date', () async {
      await db
          .into(db.draftCaptures)
          .insert(
            DraftCapturesCompanion.insert(
              title: const Value('Buy mi'),
              priority: const Value(Priority.oneFlag),
              dueDate: Value(Day(2026, 12, 28)),
            ),
          );
      expect(await only('draft_capture'), {
        'id': 1,
        'title': 'Buy mi',
        'priority': 1,
        'due_date': '2026-12-28',
      });
    });

    test('allows an empty title, because flags can be picked first', () async {
      await db.customStatement('INSERT INTO draft_capture DEFAULT VALUES');
      expect((await only('draft_capture'))['title'], '');
    });

    test('refuses a second row', () async {
      await db.customStatement('INSERT INTO draft_capture DEFAULT VALUES');
      for (final id in [1, 2]) {
        await expectLater(
          db.customStatement('INSERT INTO draft_capture (id) VALUES ($id)'),
          refused,
        );
      }
    });

    test('refuses invalid flags', () async {
      await expectLater(
        db.customStatement('INSERT INTO draft_capture (priority) VALUES (3)'),
        refused,
      );
    });
  });
}
