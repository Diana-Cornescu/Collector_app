import 'dart:io';

import 'package:collector/data/app_database.dart';
import 'package:collector/data/drift_draft_capture_data_access.dart';
import 'package:collector/data/drift_todo_data_access.dart';
import 'package:collector/domain/day.dart';
import 'package:collector/domain/draft_capture.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/todo.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftTodoDataAccess todos;
  late DriftDraftCaptureDataAccess drafts;
  late DateTime now;
  late int nextId;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 25, 10);
    nextId = 1;
    todos = DriftTodoDataAccess(db, now: () => now, newId: () => '${nextId++}');
    drafts = DriftDraftCaptureDataAccess(db);
  });
  tearDown(() => db.close());

  Future<List<Todo>> inbox() => todos.watchInbox().first;
  Future<List<Todo>> archive() => todos.watchArchive().first;
  List<String> titles(List<Todo> list) => [for (final t in list) t.title];

  void wait([Duration time = const Duration(minutes: 1)]) =>
      now = now.add(time);

  /// Adds a to-do and returns its id.
  Future<String> add(String title, {Priority priority = Priority.none}) async {
    final id = '$nextId';
    await todos.add(DraftCapture(title: title, priority: priority));
    return id;
  }

  group('add', () {
    test('saves every field, with a clean title', () async {
      await todos.add(
        DraftCapture(
          title: '  Buy\nmilk ',
          priority: Priority.oneFlag,
          dueDate: Day(2026, 12, 28),
        ),
      );
      expect(await inbox(), [
        Todo(
          id: '1',
          title: 'Buy milk',
          done: false,
          dueDate: Day(2026, 12, 28),
          priority: Priority.oneFlag,
          archived: false,
          createdAt: now,
          lastEditedAt: now,
        ),
      ]);
      expect(await archive(), isEmpty);
    });

    test('keeps very long titles and unusual characters whole', () async {
      final title = "Robert'); DROP TABLE todos;-- 📦 ${'long ' * 20000}end";
      await add(title);
      expect((await inbox()).single.title, title);
    });

    test('refuses a blank title and keeps the draft', () async {
      const draft = DraftCapture(title: ' \n ', priority: Priority.twoFlags);
      await drafts.save(draft);
      await expectLater(todos.add(draft), throwsArgumentError);
      expect(await inbox(), isEmpty);
      expect(await drafts.read(), draft);
    });

    test('clears the draft', () async {
      const draft = DraftCapture(title: 'Buy milk');
      await drafts.save(draft);
      await todos.add(draft);
      expect(await drafts.read(), const DraftCapture());
    });

    // Makes one half of the save fail, to check that neither half happens.
    for (final (name, trigger) in [
      ('saving the to-do', 'BEFORE INSERT ON todos'),
      ('clearing the draft', 'BEFORE DELETE ON draft_capture'),
    ]) {
      test('saves nothing and keeps the draft if $name fails', () async {
        const draft = DraftCapture(title: 'Buy milk');
        await drafts.save(draft);
        await db.customStatement(
          'CREATE TRIGGER fail $trigger '
          "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
        );
        await expectLater(todos.add(draft), throwsA(isA<SqliteException>()));
        expect(await inbox(), isEmpty);
        expect(await drafts.read(), draft);
      });
    }

    test('saves times in UTC, to the millisecond', () async {
      now = DateTime.fromMicrosecondsSinceEpoch(1798194600123456);
      await add('Buy milk');
      final created = (await inbox()).single.createdAt;
      expect(created.isUtc, isTrue);
      expect(created.microsecondsSinceEpoch, 1798194600123000);
    });

    test('creates a different id each time by default', () async {
      final real = DriftTodoDataAccess(db);
      await real.add(const DraftCapture(title: 'a'));
      await real.add(const DraftCapture(title: 'b'));
      final ids = {for (final t in await inbox()) t.id};
      expect(ids, hasLength(2));
      final uuidV4 = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      );
      expect(ids, everyElement(matches(uuidV4)));
    });
  });

  test('the inbox shows most flags first, then newest', () async {
    await add('old');
    wait();
    await add('urgent', priority: Priority.twoFlags);
    wait();
    await add('new');
    expect(titles(await inbox()), ['urgent', 'new', 'old']);
  });

  group('edit', () {
    test('changes only that to-do, and its edit time', () async {
      final id = await add('Buy milk', priority: Priority.oneFlag);
      await add('Other');
      final created = now;
      wait();
      await todos.edit(
        id,
        title: ' Buy oat milk\n',
        priority: Priority.none,
        dueDate: Day(2026, 12, 28),
      );
      final list = await inbox();
      final edited = list.firstWhere((t) => t.id == id);
      expect(edited.title, 'Buy oat milk');
      expect(edited.priority, Priority.none);
      expect(edited.dueDate, Day(2026, 12, 28));
      expect(edited.createdAt, created);
      expect(edited.lastEditedAt, now);
      expect(list.firstWhere((t) => t.id != id).lastEditedAt, created);
    });

    test('can remove the due date', () async {
      await todos.add(
        DraftCapture(title: 'Buy milk', dueDate: Day(2026, 12, 28)),
      );
      await todos.edit(
        '1',
        title: 'Buy milk',
        priority: Priority.none,
        dueDate: null,
      );
      expect((await inbox()).single.dueDate, isNull);
    });

    test('refuses a blank title and changes nothing', () async {
      final id = await add('Buy milk');
      final before = await inbox();
      wait();
      await expectLater(
        todos.edit(id, title: '  ', priority: Priority.twoFlags, dueDate: null),
        throwsArgumentError,
      );
      expect(await inbox(), before);
    });
  });

  test('ticking moves a to-do to the archive as done', () async {
    final id = await add('Buy milk');
    wait();
    await todos.tick(id);
    expect(await inbox(), isEmpty);
    final ticked = (await archive()).single;
    expect((ticked.done, ticked.archived), (true, true));
    expect(ticked.lastEditedAt, now);
  });

  test('archiving by hand does not mark it done', () async {
    final id = await add('Buy milk');
    wait();
    await todos.archive(id);
    expect(await inbox(), isEmpty);
    final archived = (await archive()).single;
    expect((archived.done, archived.archived), (false, true));
    expect(archived.lastEditedAt, now);
  });

  test('putting back makes it open, with flags and date unchanged', () async {
    await todos.add(
      DraftCapture(
        title: 'Buy milk',
        priority: Priority.twoFlags,
        dueDate: Day(2026, 12, 28),
      ),
    );
    final before = (await inbox()).single;
    for (final leave in [todos.tick, todos.archive]) {
      await leave('1');
      wait();
      await todos.putBack('1');
      expect(await archive(), isEmpty);
      final after = (await inbox()).single;
      expect(after.lastEditedAt, now);
      expect(
        after.toJson()..remove('last_edited_at'),
        before.toJson()..remove('last_edited_at'),
      );
    }
  });

  test('the archive shows the latest change first', () async {
    final first = await add('first');
    final second = await add('second', priority: Priority.twoFlags);
    final third = await add('third');
    for (final id in [second, third, first]) {
      wait();
      await todos.tick(id);
    }
    expect(titles(await archive()), ['first', 'third', 'second']);
  });

  test('deleting removes one to-do for good, open or archived', () async {
    final open = await add('open');
    final archived = await add('archived');
    await add('kept');
    await todos.archive(archived);
    await todos.delete(open);
    await todos.delete(archived);
    expect(titles(await inbox()), ['kept']);
    expect(await archive(), isEmpty);
  });

  test('a to-do that no longer exists cannot be changed', () async {
    await add('kept');
    final before = await inbox();
    await expectLater(todos.tick('gone'), throwsStateError);
    await expectLater(todos.archive('gone'), throwsStateError);
    await expectLater(todos.putBack('gone'), throwsStateError);
    await expectLater(
      todos.edit('gone', title: 'x', priority: Priority.none, dueDate: null),
      throwsStateError,
    );
    // Already the wanted result, so not an error.
    await todos.delete('gone');
    expect(await inbox(), before);
  });

  test('the live lists update after every change', () async {
    final seenInbox = <List<String>>[];
    final seenArchive = <List<String>>[];
    final listening = [
      todos.watchInbox().listen((list) => seenInbox.add(titles(list))),
      todos.watchArchive().listen((list) => seenArchive.add(titles(list))),
    ];

    Future<void> expectLists(List<String> inbox, List<String> archive) async {
      await pumpEventQueue();
      expect(seenInbox.last, inbox);
      expect(seenArchive.last, archive);
    }

    await expectLists([], []);
    final id = await add('a');
    await expectLists(['a'], []);
    await todos.edit(id, title: 'b', priority: Priority.none, dueDate: null);
    await expectLists(['b'], []);
    await todos.tick(id);
    await expectLists([], ['b']);
    await todos.putBack(id);
    await expectLists(['b'], []);
    await todos.archive(id);
    await expectLists([], ['b']);
    await todos.delete(id);
    await expectLists([], []);
    for (final subscription in listening) {
      await subscription.cancel();
    }
  });

  test('everything is still there after closing and reopening', () async {
    final folder = Directory.systemTemp.createTempSync('collector_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/collector.sqlite');
    const draft = DraftCapture(title: 'half-typ', priority: Priority.oneFlag);

    await db.close();
    db = AppDatabase(NativeDatabase(file));
    final before = DriftTodoDataAccess(db);
    await before.add(const DraftCapture(title: 'open'));
    await before.add(const DraftCapture(title: 'ticked'));
    await before.tick(
      (await before.watchInbox().first)
          .firstWhere((t) => t.title == 'ticked')
          .id,
    );
    await DriftDraftCaptureDataAccess(db).save(draft);
    final inboxBefore = await before.watchInbox().first;
    final archiveBefore = await before.watchArchive().first;
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    final after = DriftTodoDataAccess(db);
    expect(await after.watchInbox().first, inboxBefore);
    expect(await after.watchArchive().first, archiveBefore);
    expect(titles(archiveBefore), ['ticked']);
    expect(await DriftDraftCaptureDataAccess(db).read(), draft);
  });
}
