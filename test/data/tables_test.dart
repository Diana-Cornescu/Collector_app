import 'package:collector/data/app_database.dart';
import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/shortlist.dart';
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

  Future<void> insertProject([Map<String, String> changes = const {}]) =>
      insert('projects', {
        'id': "'p'",
        'title': "'Paint the hallway'",
        ...times,
        ...changes,
      });

  Future<void> insertSubtask([Map<String, String> changes = const {}]) =>
      insert('subtasks', {
        'id': "'s'",
        'project_id': "'p'",
        'title': "'Buy paint'",
        ...times,
        ...changes,
      });

  Future<void> insertRoutine([Map<String, String> changes = const {}]) =>
      insert('routines', {
        'id': "'r'",
        'title': "'Do the laundry'",
        ...times,
        ...changes,
      });

  final refused = throwsA(isA<SqliteException>());

  group('todos', () {
    test('starts open, with no flags or due date', () async {
      await insertTodo();
      final row = await only('todos');
      expect(row['done'], 0);
      expect(row['pinned'], 0);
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
              pinned: const Value(true),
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
        'pinned': 1,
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
      expect(row['pinned'], 0);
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

  group('projects', () {
    setUp(insertGoal);

    test('starts active, with no goal or end date', () async {
      await insertProject();
      final row = await only('projects');
      expect(row['snooze'], 0);
      expect(row['pinned'], 0);
      expect(row['archived'], 0);
      expect(row['goal_id'], isNull);
      expect(row['end_date'], isNull);
    });

    test('stores every field in a readable form', () async {
      await db
          .into(db.projects)
          .insert(
            ProjectsCompanion.insert(
              id: 'p',
              goalId: const Value('g'),
              title: 'Paint the hallway',
              endDate: Value(Day(2026, 12, 28)),
              snooze: const Value(true),
              pinned: const Value(true),
              archived: const Value(true),
              createdAt: DateTime.utc(2026, 12, 25, 10, 30, 0, 123),
              lastEditedAt: DateTime.utc(2026, 12, 26),
            ),
          );
      expect(await only('projects'), {
        'id': 'p',
        'goal_id': 'g',
        'title': 'Paint the hallway',
        'end_date': '2026-12-28',
        'snooze': 1,
        'pinned': 1,
        'archived': 1,
        'created_at': '2026-12-25T10:30:00.123Z',
        'last_edited_at': '2026-12-26T00:00:00.000Z',
      });
    });

    test('refuses anything that is not valid', () async {
      for (final (column, value) in [
        ('id', 'NULL'),
        ('title', "''"),
        ('title', "'  '"),
        ('title', 'NULL'),
        ('end_date', "'soon'"),
        ('end_date', "'2026-02-30'"),
        ('goal_id', "'missing'"),
      ]) {
        await expectLater(
          insertProject({column: value}),
          refused,
          reason: '$column = $value',
        );
      }
      await insertProject();
      await expectLater(insertProject(), refused, reason: 'repeated id');
    });

    test('stay without a goal when theirs is deleted', () async {
      await insertProject({'goal_id': "'g'"});
      await db.customStatement("DELETE FROM goals WHERE id = 'g'");
      final row = await only('projects');
      expect(row['goal_id'], isNull);
      expect(row['title'], 'Paint the hallway');
    });
  });

  group('subtasks', () {
    setUp(insertProject);

    test('starts open, with no flags or due date', () async {
      await insertSubtask();
      final row = await only('subtasks');
      expect(row['done'], 0);
      expect(row['archived'], 0);
      expect(row['priority'], 0);
      expect(row['due_date'], isNull);
    });

    test('stores every field in a readable form', () async {
      await db
          .into(db.subtasks)
          .insert(
            SubtasksCompanion.insert(
              id: 's',
              projectId: 'p',
              title: 'Buy paint',
              done: const Value(true),
              dueDate: Value(Day(2026, 12, 28)),
              priority: const Value(Priority.twoFlags),
              archived: const Value(true),
              createdAt: DateTime.utc(2026, 12, 25, 10, 30, 0, 123),
              lastEditedAt: DateTime.utc(2026, 12, 26),
            ),
          );
      expect(await only('subtasks'), {
        'id': 's',
        'project_id': 'p',
        'title': 'Buy paint',
        'done': 1,
        'due_date': '2026-12-28',
        'priority': 2,
        'archived': 1,
        'created_at': '2026-12-25T10:30:00.123Z',
        'last_edited_at': '2026-12-26T00:00:00.000Z',
      });
    });

    test('refuses anything that is not valid', () async {
      for (final (column, value) in [
        ('id', 'NULL'),
        ('title', "''"),
        ('title', "'  '"),
        ('title', 'NULL'),
        ('priority', '-1'),
        ('priority', '3'),
        ('due_date', "'soon'"),
        ('due_date', "'2026-02-30'"),
        ('project_id', "'missing'"),
        ('project_id', 'NULL'),
      ]) {
        await expectLater(
          insertSubtask({column: value}),
          refused,
          reason: '$column = $value',
        );
      }
      await insertSubtask();
      await expectLater(insertSubtask(), refused, reason: 'repeated id');
    });

    test('refuses a done subtask that is not archived', () async {
      await expectLater(insertSubtask({'done': '1'}), refused);
      await insertSubtask({'done': '1', 'archived': '1'});
      await expectLater(
        db.customStatement('UPDATE subtasks SET archived = 0'),
        refused,
      );
      await insertSubtask({'id': "'by hand'", 'archived': '1'});
    });

    test('are deleted with their project, and no others', () async {
      await insertProject({'id': "'other'"});
      await insertSubtask();
      await insertSubtask({'id': "'archived'", 'archived': '1'});
      await insertSubtask({'id': "'kept'", 'project_id': "'other'"});
      await db.customStatement("DELETE FROM projects WHERE id = 'p'");
      expect((await only('subtasks'))['id'], 'kept');
    });
  });

  group('routines', () {
    test('starts open and never done', () async {
      await insertRoutine();
      final row = await only('routines');
      expect(row['archived'], 0);
      expect(row['pinned'], 0);
      expect(row['last_done'], isNull);
    });

    test('stores every field in a readable form', () async {
      await db
          .into(db.routines)
          .insert(
            RoutinesCompanion.insert(
              id: 'r',
              title: 'Do the laundry',
              lastDone: Value(DateTime.utc(2026, 12, 24, 18, 5, 0, 7)),
              pinned: const Value(true),
              archived: const Value(true),
              createdAt: DateTime.utc(2026, 12, 25, 10, 30, 0, 123),
              lastEditedAt: DateTime.utc(2026, 12, 26),
            ),
          );
      expect(await only('routines'), {
        'id': 'r',
        'title': 'Do the laundry',
        'last_done': '2026-12-24T18:05:00.007Z',
        'pinned': 1,
        'archived': 1,
        'created_at': '2026-12-25T10:30:00.123Z',
        'last_edited_at': '2026-12-26T00:00:00.000Z',
      });
    });

    test('refuses anything that is not valid', () async {
      for (final (column, value) in [
        ('id', 'NULL'),
        ('title', "''"),
        ('title', "'  '"),
        ('title', 'NULL'),
      ]) {
        await expectLater(
          insertRoutine({column: value}),
          refused,
          reason: '$column = $value',
        );
      }
      await insertRoutine();
      await expectLater(insertRoutine(), refused, reason: 'repeated id');
    });
  });

  group('settings', () {
    Future<void> insertSetting(String name, String value) =>
        insert('settings', {'name': name, 'value': value});

    test('starts empty', () async {
      expect(await db.select(db.settings).get(), isEmpty);
    });

    test('keeps one row per setting', () async {
      await insertSetting("'max_pins'", "'4'");
      await insertSetting("'other'", "'on'");
      await expectLater(insertSetting("'max_pins'", "'5'"), refused);
      expect([
        for (final row in await db.select(db.settings).get())
          (row.name, row.value),
      ], unorderedEquals([('max_pins', '4'), ('other', 'on')]));
    });

    test('refuses an empty name or value', () async {
      for (final empty in ["''", "'  '", 'NULL']) {
        await expectLater(
          insertSetting(empty, "'4'"),
          refused,
          reason: 'name $empty',
        );
        await expectLater(
          insertSetting("'max_pins'", empty),
          refused,
          reason: 'value $empty',
        );
      }
    });
  });

  group('shortlist', () {
    Future<void> insertShortlisted([Map<String, String> changes = const {}]) =>
        insert('shortlist', {
          'item_type': "'todo'",
          'item_id': "'a'",
          'added_at': "'2026-12-25T10:30:00.123Z'",
          ...changes,
        });

    test('starts with the default decay, not reset', () async {
      await insertShortlisted();
      final row = await db.select(db.shortlist).getSingle();
      expect(row.decayOverride, isNull);
      expect(row.resetAt, isNull);
    });

    test('stores every field in a readable form', () async {
      await db
          .into(db.shortlist)
          .insert(
            ShortlistCompanion.insert(
              itemType: ShortlistType.strategy,
              itemId: 's',
              decayOverride: const Value(7),
              addedAt: DateTime.utc(2026, 12, 25, 10, 30, 0, 123),
              resetAt: Value(DateTime.utc(2026, 12, 26)),
            ),
          );
      expect(await only('shortlist'), {
        'item_type': 'strategy',
        'item_id': 's',
        'decay_override': 7,
        'added_at': '2026-12-25T10:30:00.123Z',
        'reset_at': '2026-12-26T00:00:00.000Z',
      });
    });

    test('accepts to-dos, strategies, subtasks and routines only', () async {
      for (final type in ['todo', 'strategy', 'subtask', 'routine']) {
        await insertShortlisted({'item_type': "'$type'"});
      }
      expect([
        for (final row in await db.select(db.shortlist).get()) row.itemType,
      ], unorderedEquals(ShortlistType.values));
      for (final type in ["'goal'", "'project'", "'note'", "''", 'NULL']) {
        await expectLater(
          insertShortlisted({'item_type': type}),
          refused,
          reason: type,
        );
      }
    });

    test('lists an item once', () async {
      await insertShortlisted();
      await expectLater(insertShortlisted(), refused);
      await insertShortlisted({'item_id': "'b'"});
      expect(await db.select(db.shortlist).get(), hasLength(2));
    });

    test('accepts 1 to 30 days and nothing else', () async {
      for (final days in ['1', '30']) {
        await insertShortlisted({'item_id': "'$days'", 'decay_override': days});
      }
      for (final days in ['0', '31', '-1', "'soon'"]) {
        await expectLater(
          insertShortlisted({'decay_override': days}),
          refused,
          reason: days,
        );
      }
    });

    test('refuses a missing id or time', () async {
      for (final column in ['item_id', 'added_at']) {
        await expectLater(
          insertShortlisted({column: 'NULL'}),
          refused,
          reason: column,
        );
      }
    });
  });

  group('notes', () {
    Future<void> insertNote([Map<String, String> changes = const {}]) => insert(
      'notes',
      {'id': "'n'", 'content': "'Near the tap'", ...times, ...changes},
    );

    test('starts open, with no title or link', () async {
      await insertNote();
      final row = await db.select(db.notes).getSingle();
      expect(row.title, isNull);
      expect((row.goalId, row.projectId), (null, null));
      expect(row.archived, isFalse);
    });

    test('stores every field in a readable form', () async {
      await insertGoal();
      await db
          .into(db.notes)
          .insert(
            NotesCompanion.insert(
              id: 'n',
              title: const Value('Where to put it'),
              content: 'Near the tap.\n\n  Not in the shade.',
              goalId: const Value('g'),
              archived: const Value(true),
              createdAt: DateTime.utc(2026, 12, 25, 10, 30, 0, 123),
              lastEditedAt: DateTime.utc(2026, 12, 26),
            ),
          );
      expect(await only('notes'), {
        'id': 'n',
        'title': 'Where to put it',
        'content': 'Near the tap.\n\n  Not in the shade.',
        'goal_id': 'g',
        'project_id': null,
        'archived': 1,
        'created_at': '2026-12-25T10:30:00.123Z',
        'last_edited_at': '2026-12-26T00:00:00.000Z',
      });
    });

    test('needs a title or some text', () async {
      await insertNote({'id': "'1'", 'title': "'Tap'", 'content': "''"});
      await insertNote({'id': "'2'", 'title': "'Tap'"});
      for (final content in ["''", "'   '"]) {
        await expectLater(
          insertNote({'content': content}),
          refused,
          reason: content,
        );
      }
    });

    test('links to a goal or a project, but not both', () async {
      await insertGoal();
      await insertProject();
      await insertNote({'id': "'1'", 'goal_id': "'g'"});
      await insertNote({'id': "'2'", 'project_id': "'p'"});
      await expectLater(
        insertNote({'goal_id': "'g'", 'project_id': "'p'"}),
        refused,
      );
    });

    test('refuses anything that is not valid', () async {
      for (final (column, value) in [
        ('id', 'NULL'),
        ('title', "''"),
        ('title', "'  '"),
        ('content', 'NULL'),
        ('goal_id', "'missing'"),
        ('project_id', "'missing'"),
      ]) {
        await expectLater(
          insertNote({column: value}),
          refused,
          reason: '$column = $value',
        );
      }
      await insertNote();
      await expectLater(insertNote(), refused, reason: 'repeated id');
    });

    test('stay without a link when their goal or project is deleted', () async {
      await insertGoal();
      await insertGoal({'id': "'g2'"});
      await insertProject();
      await insertNote({'id': "'1'", 'goal_id': "'g'"});
      await insertNote({'id': "'2'", 'project_id': "'p'", 'archived': '1'});
      await insertNote({'id': "'3'", 'goal_id': "'g2'"});
      await db.customStatement("DELETE FROM goals WHERE id = 'g'");
      await db.customStatement('DELETE FROM projects');
      final rows = await db.select(db.notes).get();
      expect(
        [for (final n in rows) (n.id, n.goalId, n.projectId, n.archived)],
        unorderedEquals([
          ('1', null, null, false),
          ('2', null, null, true),
          ('3', 'g2', null, false),
        ]),
      );
      expect(
        {for (final n in rows) n.lastEditedAt},
        {DateTime.utc(2026, 12, 25, 10, 30, 0, 123)},
      );
    });
  });
}
