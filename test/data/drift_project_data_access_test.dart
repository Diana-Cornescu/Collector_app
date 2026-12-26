import 'dart:io';

import 'package:collector/data/app_database.dart';
import 'package:collector/data/drift_goal_data_access.dart';
import 'package:collector/data/drift_project_data_access.dart';
import 'package:collector/data/drift_subtask_data_access.dart';
import 'package:collector/domain/day.dart';
import 'package:collector/domain/goal.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/project.dart';
import 'package:collector/domain/subtask.dart';
import 'package:collector/domain/subtask_data_access.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Projects, subtasks and linked goals are tested together, because much of what
// matters is how they affect each other.
void main() {
  late AppDatabase db;
  late DriftGoalDataAccess goals;
  late DriftProjectDataAccess projects;
  late DriftSubtaskDataAccess subtasks;
  late DateTime now;
  late int nextId;

  void open(AppDatabase database) {
    db = database;
    DateTime clock() => now;
    String newId() => '${nextId++}';
    goals = DriftGoalDataAccess(db, now: clock, newId: newId);
    projects = DriftProjectDataAccess(db, now: clock, newId: newId);
    subtasks = DriftSubtaskDataAccess(db, now: clock, newId: newId);
  }

  setUp(() {
    now = DateTime.utc(2026, 12, 25, 10);
    nextId = 1;
    open(AppDatabase(NativeDatabase.memory()));
  });
  tearDown(() => db.close());

  void wait() => now = now.add(const Duration(minutes: 1));

  Future<List<Project>> openProjects() => projects.watchOpen().first;
  Future<List<Project>> archivedProjects() => projects.watchArchive().first;
  Future<Project> project(String id) async =>
      (await projects.watchOne(id).first)!;
  Future<Goal> goal(String id) async => (await goals.watchOne(id).first)!;
  Future<ProjectSubtasks> of(String projectId) =>
      subtasks.watchProject(projectId).first;

  List<String> titles(List<Project> list) => [for (final p in list) p.title];
  List<String> names(List<Subtask> list) => [for (final s in list) s.title];

  Future<String> addGoal([String title = 'Get a job']) async {
    final id = '$nextId';
    await goals.add(title);
    return id;
  }

  Future<String> addProject([
    String title = 'Paint the hallway',
    String? goalId,
  ]) async {
    final id = '$nextId';
    await projects.add(title);
    if (goalId != null) {
      await projects.edit(
        id,
        title: title,
        goalId: goalId,
        endDate: null,
        snooze: false,
      );
    }
    return id;
  }

  Future<String> addSubtask(
    String projectId, [
    String title = 'Buy paint',
    Day? dueDate,
  ]) async {
    final id = '$nextId';
    await subtasks.add(projectId, title, dueDate: dueDate);
    return id;
  }

  group('projects', () {
    test('adding saves an active project with a clean title', () async {
      await projects.add('  Paint\nthe hallway ');
      expect(await openProjects(), [
        Project(
          id: '1',
          title: 'Paint the hallway',
          goal: null,
          endDate: null,
          snooze: false,
          pinned: false,
          archived: false,
          createdAt: now,
          lastEditedAt: now,
          openSubtasks: 0,
          archivedSubtasks: 0,
          nextDueDate: null,
        ),
      ]);
      expect(await archivedProjects(), isEmpty);
    });

    test('a blank title is refused and nothing changes', () async {
      final id = await addProject();
      final before = await openProjects();
      await expectLater(projects.add(' \n '), throwsArgumentError);
      await expectLater(
        projects.edit(
          id,
          title: '  ',
          goalId: null,
          endDate: Day(2027, 1, 5),
          snooze: true,
        ),
        throwsArgumentError,
      );
      expect(await openProjects(), before);
    });

    test('editing saves every field, and can clear them again', () async {
      final goalId = await addGoal();
      final id = await addProject();
      final created = now;
      wait();
      await projects.edit(
        id,
        title: ' Paint it ',
        goalId: goalId,
        endDate: Day(2027, 1, 5),
        snooze: true,
      );
      var after = await project(id);
      expect((after.title, after.snooze), ('Paint it', true));
      expect(after.goal, (id: goalId, title: 'Get a job', archived: false));
      expect(after.endDate, Day(2027, 1, 5));
      expect((after.createdAt, after.lastEditedAt), (created, now));

      await projects.edit(
        id,
        title: 'Paint it',
        goalId: null,
        endDate: null,
        snooze: false,
      );
      after = await project(id);
      expect((after.goal, after.endDate, after.snooze), (null, null, false));
    });

    test('a goal that does not exist cannot be linked', () async {
      final id = await addProject();
      final before = await openProjects();
      await expectLater(
        projects.edit(
          id,
          title: 'Other',
          goalId: 'missing',
          endDate: null,
          snooze: false,
        ),
        throwsA(anything),
      );
      expect(await openProjects(), before);
    });

    test('archiving and putting back leaves subtasks unchanged', () async {
      final goalId = await addGoal();
      final id = await addProject('Paint the hallway', goalId);
      await addSubtask(id, 'a', Day(2027, 1, 5));
      await subtasks.tick(await addSubtask(id, 'b'));
      final before = await of(id);

      wait();
      await projects.archive(id);
      expect(await openProjects(), isEmpty);
      final archived = (await archivedProjects()).single;
      expect((archived.archived, archived.lastEditedAt), (true, now));
      expect((archived.openSubtasks, archived.archivedSubtasks), (1, 1));

      await projects.putBack(id);
      expect(await archivedProjects(), isEmpty);
      expect((await openProjects()).single.goal!.id, goalId);
      final after = await of(id);
      expect(after.open, before.open);
      expect(after.archived, before.archived);
    });

    test('the archive shows the latest change first', () async {
      final ids = [for (final t in 'abc'.split('')) await addProject(t)];
      for (final i in [1, 2, 0]) {
        wait();
        await projects.archive(ids[i]);
      }
      expect(titles(await archivedProjects()), ['a', 'c', 'b']);
    });

    test('deleting takes its subtasks and nothing else', () async {
      final goalId = await addGoal();
      final gone = await addProject('gone', goalId);
      final kept = await addProject('kept', goalId);
      await subtasks.tick(await addSubtask(gone, 'done'));
      await addSubtask(gone, 'open');
      await addSubtask(kept, 'other');
      await projects.delete(gone);

      expect(titles(await openProjects()), ['kept']);
      expect(await projects.watchOne(gone).first, isNull);
      expect(names((await of(kept)).open), ['other']);
      expect(await db.select(db.subtasks).get(), hasLength(1));
      expect((await goal(goalId)).linkedProjects, 1);
    });

    test('count subtasks and find the next due date', () async {
      final id = await addProject();
      final other = await addProject('other');
      await addSubtask(other);
      await addSubtask(id, 'no date');
      await addSubtask(id, 'late', Day(2027, 2, 1));
      await addSubtask(id, 'soon', Day(2027, 1, 5));
      await subtasks.tick(await addSubtask(id, 'done', Day(2026, 1, 1)));
      final p = await project(id);
      expect((p.openSubtasks, p.archivedSubtasks), (3, 1));
      expect(p.nextDueDate, Day(2027, 1, 5));
      expect((await project(other)).openSubtasks, 1);
      expect((await project(other)).nextDueDate, isNull);
    });
  });

  group('projects of a goal', () {
    late String goalId;
    setUp(() async => goalId = await addGoal());

    test('are only its own that are not archived', () async {
      final other = await addGoal('other');
      await addProject('mine', goalId);
      await addProject('standalone');
      await addProject('of the other', other);
      final archived = await addProject('archived', goalId);
      await projects.archive(archived);
      expect(titles(await projects.watchGoal(goalId).first), ['mine']);
      // Archived ones count, because they are linked too.
      expect((await goal(goalId)).linkedProjects, 2);
      expect((await goal(other)).linkedProjects, 1);
    });

    test('stay as they are when it is snoozed or archived', () async {
      final id = await addProject('mine', goalId);
      final before = await project(id);
      wait();
      await goals.edit(goalId, title: 'Get a job', snooze: true);
      expect(await project(id), before);
      await goals.archive(goalId);
      final after = await project(id);
      expect(after.goal, (id: goalId, title: 'Get a job', archived: true));
      expect(after.lastEditedAt, before.lastEditedAt);
      expect((after.snooze, after.archived), (false, false));
    });

    test('stay without a goal when it is deleted', () async {
      final id = await addProject('mine', goalId);
      final archived = await addProject('archived', goalId);
      await addSubtask(id);
      await projects.archive(archived);
      await goals.delete(goalId);
      expect((await project(id)).goal, isNull);
      expect((await project(id)).openSubtasks, 1);
      expect((await project(archived)).goal, isNull);
    });
  });

  group('subtasks', () {
    late String projectId;
    setUp(() async => projectId = await addProject());

    test('adding saves every field, with a clean title', () async {
      final id = '$nextId';
      await subtasks.add(
        projectId,
        ' Buy\npaint ',
        priority: Priority.oneFlag,
        dueDate: Day(2026, 12, 28),
      );
      expect((await of(projectId)).open, [
        Subtask(
          id: id,
          projectId: projectId,
          title: 'Buy paint',
          done: false,
          dueDate: Day(2026, 12, 28),
          priority: Priority.oneFlag,
          archived: false,
          createdAt: now,
          lastEditedAt: now,
        ),
      ]);
    });

    test('adding needs a title and a project', () async {
      await expectLater(subtasks.add(projectId, ' '), throwsArgumentError);
      await expectLater(subtasks.add('missing', 'x'), throwsA(anything));
      expect((await of(projectId)).open, isEmpty);
    });

    test('editing changes only that one, not its project', () async {
      final id = await addSubtask(projectId);
      await addSubtask(projectId, 'other');
      final projectBefore = await project(projectId);
      wait();
      await subtasks.edit(
        id,
        title: ' Buy primer ',
        priority: Priority.twoFlags,
        dueDate: Day(2027, 1, 5),
      );
      final (:open, archived: _) = await of(projectId);
      expect(names(open), ['Buy primer', 'other']);
      expect(open.first.priority, Priority.twoFlags);
      expect(open.first.dueDate, Day(2027, 1, 5));
      expect(open.first.lastEditedAt, now);
      expect(open.last.lastEditedAt, projectBefore.lastEditedAt);
      expect(
        (await project(projectId)).lastEditedAt,
        projectBefore.lastEditedAt,
      );

      await subtasks.edit(
        id,
        title: 'Buy primer',
        priority: Priority.none,
        dueDate: null,
      );
      final cleared = (await of(projectId)).open.first;
      expect((cleared.priority, cleared.dueDate), (Priority.none, null));
    });

    test('ticking archives it as done, by hand does not', () async {
      final ticked = await addSubtask(projectId, 'ticked', Day(2027, 1, 5));
      final byHand = await addSubtask(projectId, 'by hand');
      await subtasks.tick(ticked);
      wait();
      await subtasks.archive(byHand);
      final (:open, :archived) = await of(projectId);
      expect(open, isEmpty);
      expect(
        [for (final s in archived) (s.title, s.done)],
        [('by hand', false), ('ticked', true)],
      );

      for (final id in [ticked, byHand]) {
        await subtasks.putBack(id);
      }
      final back = await of(projectId);
      expect(back.archived, isEmpty);
      expect(
        [for (final s in back.open) (s.title, s.done, s.dueDate)],
        unorderedEquals([
          ('ticked', false, Day(2027, 1, 5)),
          ('by hand', false, null),
        ]),
      );
    });

    test('are listed in the order they were added', () async {
      for (final title in ['first', 'second', 'urgent']) {
        await addSubtask(projectId, title);
        wait();
      }
      final urgent = (await of(projectId)).open.last;
      await subtasks.edit(
        urgent.id,
        title: urgent.title,
        priority: Priority.oneFlag,
        dueDate: null,
      );
      expect(names((await of(projectId)).open), ['urgent', 'first', 'second']);
    });

    test('deleting removes only that one', () async {
      final id = await addSubtask(projectId, 'gone');
      await addSubtask(projectId, 'kept');
      await subtasks.delete(id);
      expect(names((await of(projectId)).open), ['kept']);
    });
  });

  test('something that no longer exists cannot be changed', () async {
    await expectLater(projects.archive('gone'), throwsStateError);
    await expectLater(projects.putBack('gone'), throwsStateError);
    await expectLater(
      projects.edit(
        'gone',
        title: 'x',
        goalId: null,
        endDate: null,
        snooze: false,
      ),
      throwsStateError,
    );
    await expectLater(subtasks.tick('gone'), throwsStateError);
    await expectLater(subtasks.archive('gone'), throwsStateError);
    await expectLater(subtasks.putBack('gone'), throwsStateError);
    await expectLater(
      subtasks.edit('gone', title: 'x', priority: Priority.none, dueDate: null),
      throwsStateError,
    );
    // Already the wanted result, so not an error.
    await projects.delete('gone');
    await subtasks.delete('gone');
  });

  test('the live lists update after every change', () async {
    final goalId = await addGoal();
    final id = await addProject('Paint the hallway', goalId);
    List<Project> seenOpen = [];
    List<Project> seenArchive = [];
    List<Project> seenOfGoal = [];
    Project? seenOne;
    Goal? seenGoal;
    ProjectSubtasks? seen;
    final listening = [
      projects.watchOpen().listen((list) => seenOpen = list),
      projects.watchArchive().listen((list) => seenArchive = list),
      projects.watchGoal(goalId).listen((list) => seenOfGoal = list),
      projects.watchOne(id).listen((p) => seenOne = p),
      goals.watchOne(goalId).listen((g) => seenGoal = g),
      subtasks.watchProject(id).listen((s) => seen = s),
    ];

    /// Open and archived subtasks, as the project and its lists all see them.
    Future<void> expectCounts(int open, int archived) async {
      await pumpEventQueue();
      for (final p in [seenOpen.single, seenOfGoal.single, seenOne!]) {
        expect((p.openSubtasks, p.archivedSubtasks), (open, archived));
      }
      expect((seen!.open.length, seen!.archived.length), (open, archived));
    }

    await expectCounts(0, 0);
    expect(seenGoal!.linkedProjects, 1);
    final s = await addSubtask(id, 'a', Day(2027, 1, 5));
    await expectCounts(1, 0);
    expect(seenOne!.nextDueDate, Day(2027, 1, 5));
    await subtasks.tick(s);
    await expectCounts(0, 1);
    expect(seenOne!.nextDueDate, isNull);
    await subtasks.putBack(s);
    await expectCounts(1, 0);

    await goals.edit(goalId, title: 'Renamed', snooze: false);
    await expectCounts(1, 0);
    expect(seenOne!.goal!.title, 'Renamed');

    await projects.archive(id);
    await pumpEventQueue();
    expect(seenOpen, isEmpty);
    expect(seenOfGoal, isEmpty);
    expect(seenArchive, hasLength(1));
    await projects.putBack(id);
    await expectCounts(1, 0);

    await goals.delete(goalId);
    await pumpEventQueue();
    expect(seenOfGoal, isEmpty);
    expect(seenOpen.single.goal, isNull);
    expect(seenOne!.goal, isNull);

    await projects.delete(id);
    await pumpEventQueue();
    expect(seenOpen, isEmpty);
    expect(seenOne, isNull);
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

    final id = await addProject('Paint the hallway', await addGoal());
    await addSubtask(id, 'open', Day(2027, 1, 5));
    await subtasks.tick(await addSubtask(id, 'done'));
    final projectBefore = await project(id);
    final before = await of(id);
    await db.close();

    open(AppDatabase(NativeDatabase(file)));
    expect(await project(id), projectBefore);
    final after = await of(id);
    expect(after.open, before.open);
    expect(after.archived, before.archived);
  });
}
