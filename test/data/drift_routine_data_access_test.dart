import 'dart:io';

import 'package:collector/data/app_database.dart';
import 'package:collector/data/drift_routine_data_access.dart';
import 'package:collector/domain/day.dart';
import 'package:collector/domain/routine.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftRoutineDataAccess routines;
  late DateTime now;
  late int nextId;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 25, 10);
    nextId = 1;
    routines = DriftRoutineDataAccess(
      db,
      now: () => now,
      newId: () => '${nextId++}',
    );
  });
  tearDown(() => db.close());

  Future<List<Routine>> open() => routines.watchOpen().first;
  Future<List<Routine>> archive() => routines.watchArchive().first;
  Future<Routine> find(String id) async =>
      (await open()).firstWhere((r) => r.id == id);
  List<String> titles(List<Routine> list) => [for (final r in list) r.title];

  void wait([Duration time = const Duration(minutes: 1)]) =>
      now = now.add(time);

  /// Adds a routine and returns its id.
  Future<String> add(String title) async {
    final id = '$nextId';
    await routines.add(title);
    return id;
  }

  group('add', () {
    test('saves a routine that was never done, with a clean title', () async {
      await routines.add('  Do the\nlaundry ');
      expect(await open(), [
        Routine(
          id: '1',
          title: 'Do the laundry',
          lastDone: null,
          pinned: false,
          archived: false,
          createdAt: now,
          lastEditedAt: now,
        ),
      ]);
      expect(await archive(), isEmpty);
    });

    test('refuses a blank title', () async {
      await expectLater(routines.add(' \n '), throwsArgumentError);
      expect(await open(), isEmpty);
    });
  });

  test('the list shows never done first, then the stalest', () async {
    final a = await add('done first');
    final b = await add('done last');
    wait();
    await add('never, added first');
    wait();
    await add('never, added last');
    await routines.markDone(a);
    wait();
    await routines.markDone(b);
    expect(titles(await open()), [
      'never, added first',
      'never, added last',
      'done first',
      'done last',
    ]);
  });

  group('marking as done', () {
    test('saves the time and never archives', () async {
      final id = await add('Do the laundry');
      final other = await add('Other');
      final created = now;
      wait();
      await routines.markDone(id);
      final done = await find(id);
      expect(done.lastDone, now);
      expect(done.lastDone!.isUtc, isTrue);
      expect(done.archived, isFalse);
      expect((done.createdAt, done.lastEditedAt), (created, now));
      expect(await archive(), isEmpty);
      expect((await find(other)).lastDone, isNull);
    });

    test('again keeps only the latest time', () async {
      final id = await add('Do the laundry');
      await routines.markDone(id);
      wait();
      await routines.markDone(id);
      expect((await find(id)).lastDone, now);
      expect(await open(), hasLength(1));
    });

    test('can be undone, back to the earlier time or to none', () async {
      final id = await add('Do the laundry');
      await routines.markDone(id);
      final first = now;
      wait();
      await routines.markDone(id);
      await routines.restoreLastDone(id, first);
      expect((await find(id)).lastDone, first);
      await routines.restoreLastDone(id, null);
      expect((await find(id)).lastDone, isNull);
    });
  });

  group('edit', () {
    test('changes only that routine, and its edit time', () async {
      final id = await add('Laundry');
      final other = await add('Other');
      final created = now;
      wait();
      await routines.edit(
        id,
        title: ' Do the laundry\n',
        lastDone: Day(2026, 12, 20),
      );
      final edited = await find(id);
      expect(edited.title, 'Do the laundry');
      expect(edited.lastDone, DateTime(2026, 12, 20, 12).toUtc());
      expect((edited.createdAt, edited.lastEditedAt), (created, now));
      final kept = await find(other);
      expect((kept.lastDone, kept.lastEditedAt), (null, created));
    });

    test('keeps the exact time when only the title changes', () async {
      final id = await add('Laundry');
      await routines.markDone(id);
      final done = now;
      wait(const Duration(days: 3));
      await routines.edit(
        id,
        title: 'Do the laundry',
        lastDone: Day.of(done.toLocal()),
      );
      expect((await find(id)).lastDone, done);
    });

    test('uses the current time when changed to today', () async {
      final id = await add('Do the laundry');
      wait();
      await routines.edit(
        id,
        title: 'Do the laundry',
        lastDone: Day.of(now.toLocal()),
      );
      expect((await find(id)).lastDone, now);
    });

    test('can remove the day', () async {
      final id = await add('Do the laundry');
      await routines.markDone(id);
      await routines.edit(id, title: 'Do the laundry', lastDone: null);
      expect((await find(id)).lastDone, isNull);
    });

    test('refuses a blank title and changes nothing', () async {
      final id = await add('Do the laundry');
      final before = await open();
      wait();
      await expectLater(
        routines.edit(id, title: '  ', lastDone: Day(2026, 12, 20)),
        throwsArgumentError,
      );
      expect(await open(), before);
    });
  });

  test('archiving and putting back keep when it was last done', () async {
    final id = await add('Do the laundry');
    await routines.markDone(id);
    final done = now;
    wait();
    await routines.archive(id);
    expect(await open(), isEmpty);
    final archived = (await archive()).single;
    expect((archived.archived, archived.lastDone), (true, done));
    wait();
    await routines.putBack(id);
    expect(await archive(), isEmpty);
    final back = await find(id);
    expect((back.archived, back.lastDone), (false, done));
    expect(back.lastEditedAt, now);
  });

  test('the archive shows the latest change first', () async {
    final ids = [await add('first'), await add('second')];
    await routines.archive(ids.first);
    wait();
    await routines.archive(ids.last);
    expect(titles(await archive()), ['second', 'first']);
  });

  test('deleting removes one routine for good, open or archived', () async {
    final deleted = await add('open');
    final archived = await add('archived');
    await add('kept');
    await routines.archive(archived);
    await routines.delete(deleted);
    await routines.delete(archived);
    expect(titles(await open()), ['kept']);
    expect(await archive(), isEmpty);
  });

  test('a routine that no longer exists cannot be changed', () async {
    await add('kept');
    final before = await open();
    for (final change in [
      () => routines.markDone('gone'),
      () => routines.restoreLastDone('gone', null),
      () => routines.archive('gone'),
      () => routines.putBack('gone'),
      () => routines.edit('gone', title: 'x', lastDone: Day(2026, 12, 20)),
    ]) {
      await expectLater(change(), throwsStateError);
    }
    // Already the wanted result, so not an error.
    await routines.delete('gone');
    expect(await open(), before);
  });

  test('the live lists update after every change', () async {
    final seenOpen = <List<(String, DateTime?)>>[];
    final seenArchive = <List<String>>[];
    final listening = [
      routines.watchOpen().listen(
        (list) => seenOpen.add([for (final r in list) (r.title, r.lastDone)]),
      ),
      routines.watchArchive().listen((list) => seenArchive.add(titles(list))),
    ];

    Future<void> expectLists(
      List<(String, DateTime?)> open,
      List<String> archive,
    ) async {
      await pumpEventQueue();
      expect(seenOpen.last, open);
      expect(seenArchive.last, archive);
    }

    await expectLists([], []);
    final id = await add('a');
    await expectLists([('a', null)], []);
    await routines.markDone(id);
    await expectLists([('a', now)], []);
    await routines.restoreLastDone(id, null);
    await expectLists([('a', null)], []);
    await routines.edit(id, title: 'b', lastDone: null);
    await expectLists([('b', null)], []);
    await routines.archive(id);
    await expectLists([], ['b']);
    await routines.putBack(id);
    await expectLists([('b', null)], []);
    await routines.delete(id);
    await expectLists([], []);
    for (final subscription in listening) {
      await subscription.cancel();
    }
  });

  test('everything is still there after closing and reopening', () async {
    final folder = Directory.systemTemp.createTempSync('collector_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/collector.sqlite');

    await db.close();
    db = AppDatabase(NativeDatabase(file));
    routines = DriftRoutineDataAccess(db);
    for (final title in ['never', 'done', 'archived']) {
      await routines.add(title);
    }
    final ids = {for (final r in await open()) r.title: r.id};
    await routines.markDone(ids['done']!);
    await routines.archive(ids['archived']!);
    final openBefore = await open();
    final archiveBefore = await archive();
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    routines = DriftRoutineDataAccess(db);
    expect(await open(), openBefore);
    expect(await archive(), archiveBefore);
    expect(titles(openBefore), ['never', 'done']);
    expect(titles(archiveBefore), ['archived']);
  });
}
