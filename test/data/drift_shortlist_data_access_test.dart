import 'dart:io';

import 'package:collector/data/app_database.dart';
import 'package:collector/data/drift_goal_data_access.dart';
import 'package:collector/data/drift_project_data_access.dart';
import 'package:collector/data/drift_routine_data_access.dart';
import 'package:collector/data/drift_settings_data_access.dart';
import 'package:collector/data/drift_shortlist_data_access.dart';
import 'package:collector/data/drift_strategy_data_access.dart';
import 'package:collector/data/drift_subtask_data_access.dart';
import 'package:collector/data/drift_todo_data_access.dart';
import 'package:collector/domain/day.dart';
import 'package:collector/domain/item.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/shortlist.dart';
import 'package:collector/domain/strategy.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftSettingsDataAccess settings;
  late DriftTodoDataAccess todos;
  late DriftGoalDataAccess goals;
  late DriftStrategyDataAccess strategies;
  late DriftProjectDataAccess projects;
  late DriftSubtaskDataAccess subtasks;
  late DriftRoutineDataAccess routines;
  late DriftShortlistDataAccess shortlist;
  late DateTime now;
  late int nextId;

  void open(AppDatabase database) {
    db = database;
    String newId() => '${nextId++}';
    DateTime clock() => now;
    settings = DriftSettingsDataAccess(db);
    todos = DriftTodoDataAccess(db, now: clock, newId: newId);
    goals = DriftGoalDataAccess(db, now: clock, newId: newId);
    strategies = DriftStrategyDataAccess(db, now: clock, newId: newId);
    projects = DriftProjectDataAccess(db, now: clock, newId: newId);
    subtasks = DriftSubtaskDataAccess(db, now: clock, newId: newId);
    routines = DriftRoutineDataAccess(db, now: clock, newId: newId);
    shortlist = DriftShortlistDataAccess(db, now: clock);
  }

  setUp(() async {
    // Noon on the phone's clock, so adding days never crosses midnight.
    now = DateTime(2026, 12, 20, 12);
    nextId = 1;
    open(AppDatabase(NativeDatabase.memory()));
    await goals.add('Get a job'); // 1
    await projects.add('Paint the hallway'); // 2
  });
  tearDown(() => db.close());

  void daysPass(int days) =>
      now = DateTime(now.year, now.month, now.day + days, 12);
  void minutesPass(int minutes) => now = now.add(Duration(minutes: minutes));

  ItemDataAccess access(ShortlistType type) => switch (type) {
    ShortlistType.todo => todos,
    ShortlistType.strategy => strategies,
    ShortlistType.subtask => subtasks,
    ShortlistType.routine => routines,
  };

  /// Adds an item and returns its id.
  Future<String> add(ShortlistType type, {bool listed = true}) async {
    final id = '$nextId';
    await switch (type) {
      ShortlistType.todo => todos.add('Item $id'),
      ShortlistType.strategy => strategies.add('1', 'Item $id'),
      ShortlistType.subtask => subtasks.add('2', 'Item $id'),
      ShortlistType.routine => routines.add('Item $id'),
    };
    if (listed) await shortlist.add(type, id);
    minutesPass(1);
    return id;
  }

  Future<List<ShortlistEntry>> entries() async =>
      shortlistOrder(await shortlist.watch().first, Day.of(now));

  /// The ids on the shortlist with their days left.
  Future<Map<String, int>> listed() async => {
    for (final entry in await entries())
      entry.item.id: entry.daysLeft(Day.of(now)),
  };

  Future<int> rows() async => (await db.select(db.shortlist).get()).length;

  for (final type in ShortlistType.values) {
    group('a ${type.name}', () {
      test('can be added and taken off, and is not changed by it', () async {
        final id = await add(type, listed: false);
        expect(await listed(), isEmpty);
        await shortlist.add(type, id);
        final entry = (await entries()).single;
        expect((entry.type, entry.item.id), (type, id));
        expect(entry.item.lastEditedAt, entry.item.createdAt);
        expect(await listed(), {id: 3});
        await shortlist.remove(type, id);
        expect(await listed(), isEmpty);
        await shortlist.remove(type, id);
      });

      test('added twice is listed once, with its count as it was', () async {
        final id = await add(type);
        await shortlist.setOwnDays(type, id, 5);
        daysPass(2);
        await shortlist.add(type, id);
        expect(await listed(), {id: 3});
        expect((await entries()).single.ownDays, 5);
      });

      test('starts fresh when it is added after dropping off', () async {
        final id = await add(type);
        await shortlist.resetDecay(type, id);
        await shortlist.setOwnDays(type, id, 2);
        daysPass(2);
        expect(await listed(), isEmpty);
        await shortlist.add(type, id);
        final entry = (await entries()).single;
        expect((entry.ownDays, entry.wasReset), (null, false));
        expect(await listed(), {id: 3});
      });

      test('leaves when archived, and undo brings it back as it was', () async {
        final id = await add(type);
        await shortlist.setOwnDays(type, id, 6);
        await shortlist.resetDecay(type, id);
        daysPass(1);
        final before = await entries();
        await access(type).archive(id);
        expect(await listed(), isEmpty);
        await access(type).putBack(id, undo: true);
        final after = (await entries()).single;
        expect(after.countsFrom, before.single.countsFrom);
        expect((after.ownDays, after.wasReset), (6, true));
        expect(await listed(), {id: 5});
      });

      test('does not return when it is put back from the archive', () async {
        final id = await add(type);
        final other = await add(type);
        await access(type).archive(id);
        await access(type).putBack(id);
        expect(await listed(), {other: 3});
        await shortlist.add(type, id);
        expect(await listed(), {id: 3, other: 3});
      });

      test('leaves no row behind when it is deleted', () async {
        final id = await add(type);
        final other = await add(type);
        await access(type).delete(id);
        expect(await listed(), {other: 3});
        expect(await rows(), 1);
      });

      test('cannot be added when archived or gone', () async {
        final id = await add(type, listed: false);
        await access(type).archive(id);
        await expectLater(shortlist.add(type, id), throwsStateError);
        await expectLater(shortlist.add(type, 'gone'), throwsStateError);
        expect(await rows(), 0);
      });

      test('has its decay reset once', () async {
        final id = await add(type);
        daysPass(2);
        await shortlist.resetDecay(type, id);
        expect(await listed(), {id: 3});
        daysPass(1);
        await expectLater(shortlist.resetDecay(type, id), throwsStateError);
        expect(await listed(), {id: 2});

        await shortlist.remove(type, id);
        await shortlist.add(type, id);
        await shortlist.resetDecay(type, id);
        expect((await entries()).single.wasReset, isTrue);
      });
    });
  }

  test(
    'taking off and changing one leaves the same id of another type',
    () async {
      // Real ids are never the same, but the type is still part of the key.
      await shortlist.add(ShortlistType.todo, await add(ShortlistType.todo));
      nextId--;
      final id = await add(ShortlistType.routine);
      await shortlist.setOwnDays(ShortlistType.todo, id, 9);
      await shortlist.remove(ShortlistType.routine, id);
      final entry = (await entries()).single;
      expect((entry.type, entry.ownDays), (ShortlistType.todo, 9));
    },
  );

  test('strategies and subtasks come with the title of their parent', () async {
    for (final type in ShortlistType.values) {
      await add(type);
    }
    expect(
      {for (final entry in await entries()) entry.type: entry.parentTitle},
      {
        ShortlistType.todo: null,
        ShortlistType.strategy: 'Get a job',
        ShortlistType.subtask: 'Paint the hallway',
        ShortlistType.routine: null,
      },
    );
  });

  group('ticking', () {
    test('takes a to-do or subtask off, and undo brings it back', () async {
      for (final (type, tasks) in [
        (ShortlistType.todo, todos),
        (ShortlistType.subtask, subtasks),
      ]) {
        final id = await add(type);
        daysPass(1);
        await tasks.tick(id);
        expect(await listed(), isEmpty, reason: type.name);
        await tasks.putBack(id, undo: true);
        expect(await listed(), {id: 2}, reason: type.name);

        await tasks.tick(id);
        await tasks.putBack(id);
        expect(await listed(), isEmpty, reason: type.name);
      }
    });

    test('and undo keep both the pin and the place on the shortlist', () async {
      final id = await add(ShortlistType.todo);
      await todos.pin(id);
      await todos.tick(id);
      await todos.putBack(id, undo: true, pinned: true);
      expect(await listed(), {id: 3});
      expect((await todos.watchInbox().first).single.pinned, isTrue);
    });
  });

  test('closing a strategy takes it off, and undo brings it back', () async {
    final id = await add(ShortlistType.strategy);
    await strategies.edit(
      id,
      title: 'Ask friends',
      status: StrategyStatus.closed,
      outcome: null,
      notes: '',
      priority: Priority.none,
      checkInDate: null,
    );
    expect(await listed(), isEmpty);
    await strategies.putBack(id, status: StrategyStatus.notTried, undo: true);
    expect(await listed(), {id: 3});
  });

  group('a routine', () {
    test('leaves when marked as done, and undo brings it back', () async {
      final id = await add(ShortlistType.routine);
      await routines.markDone(id);
      expect(await listed(), isEmpty);
      expect(await routines.watchOpen().first, hasLength(1));
      await routines.restoreLastDone(id, null);
      expect(await listed(), {id: 3});
    });

    test('done before it was added stays, and can be added again', () async {
      final id = await add(ShortlistType.routine, listed: false);
      await routines.markDone(id);
      minutesPass(1);
      await shortlist.add(ShortlistType.routine, id);
      expect(await listed(), {id: 3});
      minutesPass(1);
      await routines.markDone(id);
      expect(await listed(), isEmpty);
      minutesPass(1);
      await shortlist.add(ShortlistType.routine, id);
      expect(await listed(), {id: 3});
    });
  });

  group('goals and projects', () {
    test('have no effect when archived or snoozed', () async {
      final strategy = await add(ShortlistType.strategy);
      final subtask = await add(ShortlistType.subtask);
      await goals.edit('1', title: 'Get a job', snooze: true);
      await projects.edit(
        '2',
        title: 'Paint',
        goalId: '1',
        endDate: null,
        snooze: true,
      );
      expect(await listed(), {strategy: 3, subtask: 3});
      await goals.archive('1');
      await projects.archive('2');
      expect(await listed(), {strategy: 3, subtask: 3});
      final more = await add(ShortlistType.subtask);
      await goals.putBack('1');
      await projects.putBack('2');
      expect(await listed(), {strategy: 3, subtask: 3, more: 3});
    });

    test('take their strategies or subtasks with them when deleted', () async {
      await add(ShortlistType.strategy);
      final subtask = await add(ShortlistType.subtask);
      final todo = await add(ShortlistType.todo);
      await goals.delete('1');
      expect(await listed(), {subtask: 3, todo: 3});
      expect(await rows(), 2);
      await projects.delete('2');
      expect(await listed(), {todo: 3});
      expect(await rows(), 1);
    });
  });

  test('changing an item leaves its count as it was', () async {
    final todo = await add(ShortlistType.todo);
    final routine = await add(ShortlistType.routine);
    daysPass(1);
    await todos.edit(
      todo,
      title: 'New',
      priority: Priority.twoFlags,
      dueDate: null,
    );
    await todos.pin(todo);
    await routines.edit(routine, title: 'New', lastDone: null);
    expect(await listed(), {todo: 2, routine: 2});
  });

  group('days', () {
    test('of one item win over the setting until they are cleared', () async {
      final own = await add(ShortlistType.todo);
      final usual = await add(ShortlistType.todo);
      await shortlist.setOwnDays(ShortlistType.todo, own, 7);
      expect(await listed(), {usual: 3, own: 7});
      await settings.setDecayDays(5);
      expect(await listed(), {usual: 5, own: 7});
      await shortlist.setOwnDays(ShortlistType.todo, own, null);
      expect(await listed(), {own: 5, usual: 5});
    });

    test('can be 1 to 30 and nothing else', () async {
      final id = await add(ShortlistType.todo);
      for (final days in [1, 30]) {
        await shortlist.setOwnDays(ShortlistType.todo, id, days);
        expect(await listed(), {id: days});
      }
      for (final days in [-1, 0, 31]) {
        await expectLater(
          shortlist.setOwnDays(ShortlistType.todo, id, days),
          throwsRangeError,
        );
      }
      expect(await listed(), {id: 30});
    });

    test('raised again bring back what lowering them took off', () async {
      final id = await add(ShortlistType.todo);
      daysPass(2);
      await settings.setDecayDays(1);
      expect(await listed(), isEmpty);
      await settings.setDecayDays(4);
      expect(await listed(), {id: 2});
      await shortlist.setOwnDays(ShortlistType.todo, id, 2);
      expect(await listed(), isEmpty);
      await shortlist.setOwnDays(ShortlistType.todo, id, 3);
      expect(await listed(), {id: 1});
    });
  });

  group('cleaning up', () {
    test('removes only what has no days left', () async {
      await add(ShortlistType.todo);
      final long = await add(ShortlistType.routine);
      await shortlist.setOwnDays(ShortlistType.routine, long, 10);
      final reset = await add(ShortlistType.todo);
      daysPass(1);
      await shortlist.resetDecay(ShortlistType.todo, reset);
      daysPass(2);
      await shortlist.cleanUp();
      expect(await rows(), 2);
      await settings.setDecayDays(30);
      expect(await listed(), {long: 7, reset: 28});
    });

    test('follows the setting', () async {
      final id = await add(ShortlistType.todo);
      await settings.setDecayDays(5);
      daysPass(4);
      await shortlist.cleanUp();
      expect(await listed(), {id: 1});
      await settings.setDecayDays(4);
      await shortlist.cleanUp();
      expect(await rows(), 0);
    });

    test('removes rows whose item is gone', () async {
      final id = await add(ShortlistType.todo);
      await db.customStatement("DELETE FROM todos WHERE id = '$id'");
      expect(await listed(), isEmpty);
      await shortlist.cleanUp();
      expect(await rows(), 0);
    });

    test('keeps what can still be undone', () async {
      final id = await add(ShortlistType.todo);
      await todos.tick(id);
      await shortlist.cleanUp();
      await todos.putBack(id, undo: true);
      expect(await listed(), {id: 3});
    });
  });

  test('changing something that is not on the shortlist fails', () async {
    final id = await add(ShortlistType.todo, listed: false);
    for (final missing in [id, 'gone']) {
      await expectLater(
        shortlist.resetDecay(ShortlistType.todo, missing),
        throwsStateError,
      );
      await expectLater(
        shortlist.setOwnDays(ShortlistType.todo, missing, 5),
        throwsStateError,
      );
    }
    expect(await rows(), 0);
  });

  test('the live list follows every kind of change', () async {
    final id = await add(ShortlistType.subtask, listed: false);
    final seen = <List<(String, String?, int)>>[];
    final listening = shortlist.watch().listen(
      (entries) => seen.add([
        for (final e in entries) (e.item.title, e.parentTitle, e.days),
      ]),
    );
    Future<void> then(Future<void> change) async {
      await change;
      await pumpEventQueue();
    }

    await pumpEventQueue();
    expect(seen.last, isEmpty);
    await then(shortlist.add(ShortlistType.subtask, id));
    expect(seen.last, [('Item 3', 'Paint the hallway', 3)]);
    await then(settings.setDecayDays(4));
    expect(seen.last, [('Item 3', 'Paint the hallway', 4)]);
    await then(
      projects.edit(
        '2',
        title: 'Paint',
        goalId: null,
        endDate: null,
        snooze: false,
      ),
    );
    expect(seen.last, [('Item 3', 'Paint', 4)]);
    await then(
      subtasks.edit(id, title: 'New', priority: Priority.none, dueDate: null),
    );
    expect(seen.last, [('New', 'Paint', 4)]);
    await then(subtasks.tick(id));
    expect(seen.last, isEmpty);
    await listening.cancel();
  });

  test('the shortlist is the same after closing and reopening', () async {
    final folder = Directory.systemTemp.createTempSync('collector_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/collector.sqlite');

    await db.close();
    nextId = 1;
    open(AppDatabase(NativeDatabase(file)));
    await goals.add('Get a job');
    await projects.add('Paint the hallway');
    for (final type in ShortlistType.values) {
      await add(type);
    }
    await shortlist.setOwnDays(ShortlistType.todo, '3', 8);
    await shortlist.resetDecay(ShortlistType.routine, '6');
    final before = await entries();
    await db.close();

    open(AppDatabase(NativeDatabase(file)));
    expect(await entries(), before);
    expect(before, hasLength(4));
  });
}
