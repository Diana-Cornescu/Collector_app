import 'dart:io';

import 'package:collector/data/app_database.dart';
import 'package:collector/data/drift_goal_data_access.dart';
import 'package:collector/data/drift_project_data_access.dart';
import 'package:collector/data/drift_routine_data_access.dart';
import 'package:collector/data/drift_settings_data_access.dart';
import 'package:collector/data/drift_todo_data_access.dart';
import 'package:collector/domain/pin_limit.dart';
import 'package:collector/domain/pinnable_item.dart';
import 'package:collector/domain/priority.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftSettingsDataAccess settings;
  late DriftTodoDataAccess todos;
  late DriftGoalDataAccess goals;
  late DriftProjectDataAccess projects;
  late DriftRoutineDataAccess routines;
  late DateTime now;
  late int nextId;

  void open(AppDatabase database) {
    db = database;
    String newId() => '${nextId++}';
    settings = DriftSettingsDataAccess(db);
    todos = DriftTodoDataAccess(db, now: () => now, newId: newId);
    goals = DriftGoalDataAccess(db, now: () => now, newId: newId);
    projects = DriftProjectDataAccess(db, now: () => now, newId: newId);
    routines = DriftRoutineDataAccess(db, now: () => now, newId: newId);
  }

  setUp(() {
    now = DateTime.utc(2026, 12, 25, 10);
    nextId = 1;
    open(AppDatabase(NativeDatabase.memory()));
  });
  tearDown(() => db.close());

  PinnableDataAccess access(PinnableType type) => switch (type) {
    PinnableType.todo => todos,
    PinnableType.goal => goals,
    PinnableType.project => projects,
    PinnableType.routine => routines,
  };

  Future<List<PinnableItem>> list(PinnableType type) => switch (type) {
    PinnableType.todo => todos.watchInbox().first,
    PinnableType.goal => goals.watchOpen().first,
    PinnableType.project => projects.watchOpen().first,
    PinnableType.routine => routines.watchOpen().first,
  };

  /// Adds an item and returns its id.
  Future<String> add(PinnableType type, {bool pinned = false}) async {
    final id = '$nextId';
    await switch (type) {
      PinnableType.todo => todos.add('Item $id'),
      PinnableType.goal => goals.add('Item $id'),
      PinnableType.project => projects.add('Item $id'),
      PinnableType.routine => routines.add('Item $id'),
    };
    if (pinned) await access(type).pin(id);
    return id;
  }

  Future<List<String>> pins(PinnableType type) async => [
    for (final item in await list(type))
      if (item.pinned) item.id,
  ];

  Matcher limitReached(int limit) => throwsA(
    isA<PinLimitReached>().having((error) => error.limit, 'limit', limit),
  );

  for (final type in PinnableType.values) {
    group('pinning a ${type.name}', () {
      test('and unpinning it changes only that one', () async {
        final other = await add(type);
        final id = await add(type);
        expect(await pins(type), isEmpty);
        final created = now;
        now = now.add(const Duration(minutes: 1));
        await access(type).pin(id);
        expect(await pins(type), [id]);
        final items = {for (final item in await list(type)) item.id: item};
        expect(items[id]!.lastEditedAt, now);
        expect(items[other]!.lastEditedAt, created);
        await access(type).unpin(id);
        expect(await pins(type), isEmpty);
      });

      test('is refused at the limit and changes nothing', () async {
        for (var i = 0; i < 4; i++) {
          await add(type, pinned: true);
        }
        final extra = await add(type);
        final before = await list(type);
        await expectLater(access(type).pin(extra), limitReached(4));
        expect(await list(type), before);

        await settings.setMaxPins(5);
        await access(type).pin(extra);
        expect(await pins(type), hasLength(5));
      });

      test('again is fine, also at the limit', () async {
        await settings.setMaxPins(1);
        final id = await add(type, pinned: true);
        await access(type).pin(id);
        expect(await pins(type), [id]);
        await access(type).unpin(id);
        await access(type).unpin(id);
        expect(await pins(type), isEmpty);
      });

      test('ends when it is archived, which makes room', () async {
        await settings.setMaxPins(1);
        final id = await add(type, pinned: true);
        await access(type).archive(id);
        final next = await add(type, pinned: true);
        expect(await pins(type), [next]);
        await access(type).unpin(next);
        await access(type).putBack(id);
        expect(await list(type), hasLength(2));
        expect(await pins(type), isEmpty);
      });

      test('comes back when archiving is undone, if there is room', () async {
        await settings.setMaxPins(1);
        final id = await add(type, pinned: true);
        await access(type).archive(id);
        await access(type).putBack(id, pinned: true);
        expect(await pins(type), [id]);

        await access(type).archive(id);
        final next = await add(type, pinned: true);
        await access(type).putBack(id, pinned: true);
        expect(await list(type), hasLength(2));
        expect(await pins(type), [next]);
      });

      test('makes room when it is deleted', () async {
        await settings.setMaxPins(1);
        await access(type).delete(await add(type, pinned: true));
        final next = await add(type, pinned: true);
        expect(await pins(type), [next]);
      });

      test('needs one that exists and is not archived', () async {
        await expectLater(access(type).pin('gone'), throwsStateError);
        await expectLater(access(type).unpin('gone'), throwsStateError);
        await expectLater(
          access(type).putBack('gone', pinned: true),
          throwsStateError,
        );
        final id = await add(type);
        await access(type).archive(id);
        await expectLater(access(type).pin(id), throwsStateError);
      });
    });
  }

  test('each type has its own count', () async {
    await settings.setMaxPins(1);
    for (final type in PinnableType.values) {
      await add(type, pinned: true);
    }
    for (final type in PinnableType.values) {
      expect(await pins(type), hasLength(1), reason: type.name);
      final extra = await add(type);
      await expectLater(access(type).pin(extra), limitReached(1));
    }
  });

  test('ticking a to-do unpins it, and undoing pins it again', () async {
    final id = await add(PinnableType.todo, pinned: true);
    await todos.tick(id);
    expect((await todos.watchArchive().first).single.pinned, isFalse);
    await todos.putBack(id, pinned: true);
    final todo = (await todos.watchInbox().first).single;
    expect((todo.pinned, todo.done, todo.archived), (true, false, false));
  });

  test('editing and marking as done keep the pin', () async {
    final todo = await add(PinnableType.todo, pinned: true);
    await todos.edit(
      todo,
      title: 'New',
      priority: Priority.oneFlag,
      dueDate: null,
    );
    final goal = await add(PinnableType.goal, pinned: true);
    await goals.edit(goal, title: 'New', snooze: true);
    final project = await add(PinnableType.project, pinned: true);
    await projects.edit(
      project,
      title: 'New',
      goalId: goal,
      endDate: null,
      snooze: true,
    );
    final routine = await add(PinnableType.routine, pinned: true);
    await routines.edit(routine, title: 'New', lastDone: null);
    await routines.markDone(routine);
    await routines.restoreLastDone(routine, null);
    for (final type in PinnableType.values) {
      expect(await pins(type), hasLength(1), reason: type.name);
    }
  });

  group('lowering the limit', () {
    test('is refused while a type has more pins, and says which', () async {
      for (final type in [PinnableType.todo, PinnableType.routine]) {
        for (var i = 0; i < 3; i++) {
          await add(type, pinned: true);
        }
      }
      await add(PinnableType.goal, pinned: true);
      await expectLater(
        settings.setMaxPins(2),
        throwsA(
          isA<TooManyPins>().having((error) => error.types, 'types', [
            PinnableType.todo,
            PinnableType.routine,
          ]),
        ),
      );
      expect(await settings.watchMaxPins().first, 4);
      expect(await pins(PinnableType.todo), hasLength(3));

      await settings.setMaxPins(3);
      expect(await settings.watchMaxPins().first, 3);
    });

    test('works once enough are unpinned or archived', () async {
      final ids = [
        for (var i = 0; i < 3; i++)
          await add(PinnableType.project, pinned: true),
      ];
      await projects.unpin(ids[0]);
      await projects.archive(ids[1]);
      await settings.setMaxPins(1);
      expect(await settings.watchMaxPins().first, 1);
      expect(await pins(PinnableType.project), [ids[2]]);
    });
  });

  test('pins are still there after closing and reopening', () async {
    final folder = Directory.systemTemp.createTempSync('collector_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/collector.sqlite');

    await db.close();
    open(AppDatabase(NativeDatabase(file)));
    for (final type in PinnableType.values) {
      await add(type);
      await add(type, pinned: true);
    }
    final before = [for (final type in PinnableType.values) await pins(type)];
    await db.close();

    open(AppDatabase(NativeDatabase(file)));
    expect([for (final type in PinnableType.values) await pins(type)], before);
    expect(before.expand((ids) => ids), hasLength(4));
  });
}
