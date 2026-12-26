import 'dart:io';

import 'package:collector/data/app_database.dart';
import 'package:collector/data/drift_goal_data_access.dart';
import 'package:collector/data/drift_strategy_data_access.dart';
import 'package:collector/domain/day.dart';
import 'package:collector/domain/goal.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/strategy.dart';
import 'package:collector/domain/strategy_data_access.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Goals and strategies are tested together, because much of what matters is how
// they affect each other.
void main() {
  late AppDatabase db;
  late DriftGoalDataAccess goals;
  late DriftStrategyDataAccess strategies;
  late DateTime now;
  late int nextId;

  void open(AppDatabase database) {
    db = database;
    goals = DriftGoalDataAccess(db, now: () => now, newId: () => '${nextId++}');
    strategies = DriftStrategyDataAccess(
      db,
      now: () => now,
      newId: () => '${nextId++}',
    );
  }

  setUp(() {
    now = DateTime.utc(2026, 12, 25, 10);
    nextId = 1;
    open(AppDatabase(NativeDatabase.memory()));
  });
  tearDown(() => db.close());

  void wait() => now = now.add(const Duration(minutes: 1));

  Future<List<Goal>> openGoals() => goals.watchOpen().first;
  Future<List<Goal>> archivedGoals() => goals.watchArchive().first;
  Future<Goal> goal(String id) async => (await goals.watchOne(id).first)!;
  Future<GoalStrategies> of(String goalId) =>
      strategies.watchGoal(goalId).first;
  Future<Strategy> strategy(String goalId, String id) async {
    final (:open, :archived) = await of(goalId);
    return [...open, ...archived].singleWhere((s) => s.id == id);
  }

  List<String> titles(List<Goal> list) => [for (final g in list) g.title];
  List<String> names(List<Strategy> list) => [for (final s in list) s.title];

  Future<String> addGoal([String title = 'Get a job']) async {
    final id = '$nextId';
    await goals.add(title);
    return id;
  }

  Future<String> addStrategy(String goalId, [String title = 'Ask']) async {
    final id = '$nextId';
    await strategies.add(goalId, title);
    return id;
  }

  /// Changes only what is given.
  Future<void> edit(
    Strategy s, {
    StrategyStatus? status,
    StrategyOutcome? outcome,
    String? notes,
    Priority? priority,
    Day? checkInDate,
  }) => strategies.edit(
    s.id,
    title: s.title,
    status: status ?? s.status,
    outcome: outcome ?? s.outcome,
    notes: notes ?? s.notes ?? '',
    priority: priority ?? s.priority,
    checkInDate: checkInDate ?? s.checkInDate,
  );

  group('goals', () {
    test('adding saves an active goal with a clean title', () async {
      await goals.add('  Get\na job ');
      expect(await openGoals(), [
        Goal(
          id: '1',
          title: 'Get a job',
          snooze: false,
          pinned: false,
          archived: false,
          createdAt: now,
          lastEditedAt: now,
          openStrategies: 0,
          archivedStrategies: 0,
          nextCheckIn: null,
          linkedProjects: 0,
        ),
      ]);
      expect(await archivedGoals(), isEmpty);
    });

    test('a blank title is refused and nothing changes', () async {
      final id = await addGoal();
      final before = await openGoals();
      await expectLater(goals.add(' \n '), throwsArgumentError);
      await expectLater(
        goals.edit(id, title: '  ', snooze: true),
        throwsArgumentError,
      );
      expect(await openGoals(), before);
    });

    test('editing changes the title and snooze', () async {
      final id = await addGoal();
      final created = now;
      wait();
      await goals.edit(id, title: ' Find work ', snooze: true);
      final after = await goal(id);
      expect((after.title, after.snooze), ('Find work', true));
      expect((after.createdAt, after.lastEditedAt), (created, now));
      await goals.edit(id, title: 'Find work', snooze: false);
      expect((await goal(id)).snooze, isFalse);
    });

    test('archiving and putting back leaves strategies unchanged', () async {
      final id = await addGoal();
      await goals.edit(id, title: 'Get a job', snooze: true);
      final a = await addStrategy(id, 'a');
      await addStrategy(id, 'b');
      await edit(await strategy(id, a), status: StrategyStatus.closed);
      final before = await of(id);

      wait();
      await goals.archive(id);
      expect(await openGoals(), isEmpty);
      final archived = (await archivedGoals()).single;
      expect((archived.archived, archived.lastEditedAt), (true, now));
      expect((archived.openStrategies, archived.archivedStrategies), (1, 1));

      await goals.putBack(id);
      expect(await archivedGoals(), isEmpty);
      expect((await openGoals()).single.snooze, isTrue);
      final after = await of(id);
      expect(after.open, before.open);
      expect(after.archived, before.archived);
    });

    test('the archive shows the latest change first', () async {
      final ids = [for (final t in 'abc'.split('')) await addGoal(t)];
      for (final i in [1, 2, 0]) {
        wait();
        await goals.archive(ids[i]);
      }
      expect(titles(await archivedGoals()), ['a', 'c', 'b']);
    });

    test('deleting takes its strategies and nothing else', () async {
      final gone = await addGoal('gone');
      final kept = await addGoal('kept');
      final closed = await addStrategy(gone, 'closed');
      await edit(await strategy(gone, closed), status: StrategyStatus.closed);
      await addStrategy(gone, 'open');
      await addStrategy(kept, 'other');
      await goals.delete(gone);

      expect(titles(await openGoals()), ['kept']);
      expect(await goals.watchOne(gone).first, isNull);
      expect(names((await of(kept)).open), ['other']);
      final left = await db.select(db.strategies).get();
      expect(left, hasLength(1));
    });

    test('count strategies and find the next check-in', () async {
      final id = await addGoal();
      final other = await addGoal('other');
      await addStrategy(other);
      for (final (title, day, status) in [
        ('late', Day(2027, 2, 1), StrategyStatus.trying),
        ('soon', Day(2027, 1, 5), StrategyStatus.notTried),
        ('closed', Day(2026, 1, 1), StrategyStatus.closed),
      ]) {
        final s = await addStrategy(id, title);
        await edit(await strategy(id, s), status: status, checkInDate: day);
      }
      final g = await goal(id);
      expect((g.openStrategies, g.archivedStrategies), (2, 1));
      expect(g.nextCheckIn, Day(2027, 1, 5));
      expect((await goal(other)).openStrategies, 1);
      expect((await goal(other)).nextCheckIn, isNull);
    });
  });

  group('strategies', () {
    late String goalId;
    setUp(() async => goalId = await addGoal());

    test('adding needs only a title and a goal', () async {
      final id = await addStrategy(goalId, ' Ask\nfriends ');
      expect((await of(goalId)).open, [
        Strategy(
          id: id,
          goalId: goalId,
          title: 'Ask friends',
          status: StrategyStatus.notTried,
          outcome: null,
          notes: null,
          priority: Priority.none,
          checkInDate: null,
          archived: false,
          createdAt: now,
          lastEditedAt: now,
        ),
      ]);
      await expectLater(strategies.add(goalId, ' '), throwsArgumentError);
      await expectLater(strategies.add('missing', 'x'), throwsA(anything));
      expect((await of(goalId)).open, hasLength(1));
    });

    test('editing saves every field, and can clear them again', () async {
      final id = await addStrategy(goalId);
      final goalBefore = await goal(goalId);
      wait();
      await strategies.edit(
        id,
        title: ' Ask twice ',
        status: StrategyStatus.trying,
        outcome: StrategyOutcome.mixed,
        notes: ' One reply.\n\nTry again. ',
        priority: Priority.twoFlags,
        checkInDate: Day(2027, 1, 5),
      );
      var s = (await of(goalId)).open.single;
      expect(s.title, 'Ask twice');
      expect(s.status, StrategyStatus.trying);
      expect(s.outcome, StrategyOutcome.mixed);
      expect(s.notes, 'One reply.\n\nTry again.');
      expect(s.priority, Priority.twoFlags);
      expect(s.checkInDate, Day(2027, 1, 5));
      expect(s.lastEditedAt, now);
      expect((await goal(goalId)).lastEditedAt, goalBefore.lastEditedAt);

      await strategies.edit(
        id,
        title: 'Ask twice',
        status: StrategyStatus.notTried,
        outcome: null,
        notes: '  ',
        priority: Priority.none,
        checkInDate: null,
      );
      s = (await of(goalId)).open.single;
      expect((s.outcome, s.notes, s.checkInDate), (null, null, null));
      expect((s.status, s.priority), (StrategyStatus.notTried, Priority.none));
    });

    test('a blank title is refused and nothing changes', () async {
      await addStrategy(goalId);
      final before = (await of(goalId)).open;
      await expectLater(
        strategies.edit(
          before.single.id,
          title: ' ',
          status: StrategyStatus.closed,
          outcome: null,
          notes: 'x',
          priority: Priority.none,
          checkInDate: null,
        ),
        throwsArgumentError,
      );
      expect((await of(goalId)).open, before);
    });

    test('closing archives, and putting back makes it trying', () async {
      final id = await addStrategy(goalId);
      await edit(
        await strategy(goalId, id),
        status: StrategyStatus.closed,
        outcome: StrategyOutcome.worked,
        notes: 'Got it',
        checkInDate: Day(2027, 1, 5),
      );
      final (:open, :archived) = await of(goalId);
      expect(open, isEmpty);
      expect(archived.single.status, StrategyStatus.closed);

      wait();
      await strategies.putBack(id);
      final back = (await of(goalId)).open.single;
      expect((back.status, back.archived), (StrategyStatus.trying, false));
      expect(back.outcome, StrategyOutcome.worked);
      expect(back.notes, 'Got it');
      expect(back.checkInDate, Day(2027, 1, 5));
      expect(back.lastEditedAt, now);
    });

    test('undoing a close restores the earlier status', () async {
      final id = await addStrategy(goalId);
      await edit(await strategy(goalId, id), status: StrategyStatus.closed);
      await strategies.putBack(id, status: StrategyStatus.notTried);
      final back = (await of(goalId)).open.single;
      expect(back.status, StrategyStatus.notTried);
    });

    test('archiving by hand keeps the status both ways', () async {
      for (final status in [StrategyStatus.notTried, StrategyStatus.trying]) {
        final id = await addStrategy(goalId);
        await edit(await strategy(goalId, id), status: status);
        await strategies.archive(id);
        final archived = await strategy(goalId, id);
        expect((archived.status, archived.archived), (status, true));
        await strategies.putBack(id);
        final back = await strategy(goalId, id);
        expect((back.status, back.archived), (status, false));
      }
    });

    test('editing an archived one leaves it archived', () async {
      final id = await addStrategy(goalId);
      await strategies.archive(id);
      await edit(await strategy(goalId, id), notes: 'Later');
      final s = (await of(goalId)).archived.single;
      expect(s.notes, 'Later');
    });

    test('are listed in order, the archive by latest change', () async {
      final ids = <String>[];
      for (final title in ['old', 'new', 'trying', 'x', 'y']) {
        ids.add(await addStrategy(goalId, title));
        wait();
      }
      await edit(await strategy(goalId, ids[2]), status: StrategyStatus.trying);
      for (final id in [ids[4], ids[3]]) {
        wait();
        await strategies.archive(id);
      }
      final (:open, :archived) = await of(goalId);
      expect(names(open), ['trying', 'new', 'old']);
      expect(names(archived), ['x', 'y']);
    });

    test('deleting removes only that one', () async {
      final id = await addStrategy(goalId, 'gone');
      await addStrategy(goalId, 'kept');
      await strategies.delete(id);
      expect(names((await of(goalId)).open), ['kept']);
    });
  });

  test('something that no longer exists cannot be changed', () async {
    await expectLater(goals.archive('gone'), throwsStateError);
    await expectLater(goals.putBack('gone'), throwsStateError);
    await expectLater(
      goals.edit('gone', title: 'x', snooze: false),
      throwsStateError,
    );
    await expectLater(strategies.archive('gone'), throwsStateError);
    await expectLater(strategies.putBack('gone'), throwsStateError);
    await expectLater(
      strategies.edit(
        'gone',
        title: 'x',
        status: StrategyStatus.trying,
        outcome: null,
        notes: '',
        priority: Priority.none,
        checkInDate: null,
      ),
      throwsStateError,
    );
    // Already the wanted result, so not an error.
    await goals.delete('gone');
    await strategies.delete('gone');
  });

  test('the live lists update after every change', () async {
    List<Goal> seenGoals = [];
    Goal? seenGoal;
    GoalStrategies? seen;
    final id = await addGoal();
    final listening = [
      goals.watchOpen().listen((list) => seenGoals = list),
      goals.watchOne(id).listen((g) => seenGoal = g),
      strategies.watchGoal(id).listen((s) => seen = s),
    ];

    /// Open and archived strategies, as the goal and its list both see them.
    Future<void> expectCounts(int open, int archived) async {
      await pumpEventQueue();
      for (final g in [seenGoals.single, seenGoal!]) {
        expect((g.openStrategies, g.archivedStrategies), (open, archived));
      }
      expect((seen!.open.length, seen!.archived.length), (open, archived));
    }

    await expectCounts(0, 0);
    final s = await addStrategy(id);
    await expectCounts(1, 0);
    await edit(seen!.open.single, checkInDate: Day(2027, 1, 5));
    await expectCounts(1, 0);
    expect(seenGoal!.nextCheckIn, Day(2027, 1, 5));
    await strategies.archive(s);
    await expectCounts(0, 1);
    expect(seenGoal!.nextCheckIn, isNull);
    await strategies.putBack(s);
    await expectCounts(1, 0);
    await goals.edit(id, title: 'Renamed', snooze: true);
    await expectCounts(1, 0);
    expect((seenGoal!.title, seenGoal!.snooze), ('Renamed', true));
    await goals.delete(id);
    await pumpEventQueue();
    expect(seenGoals, isEmpty);
    expect(seenGoal, isNull);
    expect(seen!.open, isEmpty);
    for (final subscription in listening) {
      await subscription.cancel();
    }
  });

  test('everything is still there after closing and reopening', () async {
    final folder = Directory.systemTemp.createTempSync('collector_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/collector.sqlite');
    await db.close();
    open(AppDatabase(NativeDatabase(file)));

    final id = await addGoal();
    await addStrategy(id, 'open');
    final closed = await addStrategy(id, 'closed');
    await edit(await strategy(id, closed), status: StrategyStatus.closed);
    final goalBefore = await goal(id);
    final before = await of(id);
    await db.close();

    open(AppDatabase(NativeDatabase(file)));
    expect(await goal(id), goalBefore);
    final after = await of(id);
    expect(after.open, before.open);
    expect(after.archived, before.archived);
  });
}
