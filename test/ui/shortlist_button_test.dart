import 'package:collector/domain/day.dart';
import 'package:collector/domain/goal.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/project.dart';
import 'package:collector/domain/routine.dart';
import 'package:collector/domain/shortlist.dart';
import 'package:collector/domain/strategy.dart';
import 'package:collector/domain/subtask.dart';
import 'package:collector/domain/todo.dart';
import 'package:collector/ui/goals_page.dart';
import 'package:collector/ui/inbox_page.dart';
import 'package:collector/ui/projects_page.dart';
import 'package:collector/ui/routines_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_goal_data_access.dart';
import 'fake_item_data_access.dart';
import 'fake_note_data_access.dart';
import 'fake_project_data_access.dart';
import 'fake_routine_data_access.dart';
import 'fake_settings_data_access.dart';
import 'fake_shortlist_data_access.dart';
import 'fake_strategy_data_access.dart';
import 'fake_subtask_data_access.dart';
import 'fake_todo_data_access.dart';

final time = DateTime.utc(2026, 12);

void main() {
  late FakeTodoDataAccess todos;
  late FakeGoalDataAccess goals;
  late FakeStrategyDataAccess strategies;
  late FakeProjectDataAccess projects;
  late FakeSubtaskDataAccess subtasks;
  late FakeRoutineDataAccess routines;
  late FakeShortlistDataAccess shortlist;

  // Everything has its type as its id.
  void setUpItems({bool parentsOnHold = false}) {
    todos = FakeTodoDataAccess([
      Todo(
        id: 'todo',
        title: 'My todo',
        done: false,
        dueDate: null,
        priority: Priority.none,
        pinned: false,
        archived: false,
        createdAt: time,
        lastEditedAt: time,
      ),
    ]);
    goals = FakeGoalDataAccess([
      Goal(
        id: 'goal',
        title: 'My goal',
        snooze: parentsOnHold,
        pinned: false,
        archived: false,
        createdAt: time,
        lastEditedAt: time,
        openStrategies: 1,
        archivedStrategies: 0,
        nextCheckIn: null,
        linkedProjects: 0,
      ),
    ]);
    strategies = FakeStrategyDataAccess([
      Strategy(
        id: 'strategy',
        goalId: 'goal',
        title: 'My strategy',
        status: StrategyStatus.trying,
        outcome: null,
        notes: null,
        priority: Priority.none,
        checkInDate: null,
        archived: false,
        createdAt: time,
        lastEditedAt: time,
      ),
    ]);
    projects = FakeProjectDataAccess([
      Project(
        id: 'project',
        title: 'My project',
        goal: null,
        endDate: null,
        snooze: parentsOnHold,
        pinned: false,
        archived: false,
        createdAt: time,
        lastEditedAt: time,
        openSubtasks: 1,
        archivedSubtasks: 0,
        nextDueDate: null,
      ),
    ]);
    subtasks = FakeSubtaskDataAccess([
      Subtask(
        id: 'subtask',
        projectId: 'project',
        title: 'My subtask',
        done: false,
        dueDate: null,
        priority: Priority.none,
        archived: false,
        createdAt: time,
        lastEditedAt: time,
      ),
    ]);
    routines = FakeRoutineDataAccess([
      Routine(
        id: 'routine',
        title: 'My routine',
        lastDone: null,
        pinned: false,
        archived: false,
        createdAt: time,
        lastEditedAt: time,
      ),
    ]);
    shortlist = FakeShortlistDataAccess([
      todos,
      strategies,
      subtasks,
      routines,
    ]);
  }

  setUp(setUpItems);

  FakeItemDataAccess items(ShortlistType type) => switch (type) {
    ShortlistType.todo => todos,
    ShortlistType.strategy => strategies,
    ShortlistType.subtask => subtasks,
    ShortlistType.routine => routines,
  };

  final settings = FakeSettingsDataAccess();
  Day today() => Day(2026, 12, 25);

  Widget goalsPage() => GoalsPage(
    notes: FakeNoteDataAccess(),
    goals: goals,
    strategies: strategies,
    projects: projects,
    subtasks: subtasks,
    shortlist: shortlist,
    settings: settings,
    today: today,
  );
  Widget projectsPage() => ProjectsPage(
    notes: FakeNoteDataAccess(),
    projects: projects,
    subtasks: subtasks,
    goals: goals,
    shortlist: shortlist,
    settings: settings,
    today: today,
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> show(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(MaterialApp(home: page));
    await tester.pumpAndSettle();
  }

  /// Opens the edit page of the item of this [type], the way a user would.
  Future<void> open(WidgetTester tester, ShortlistType type) async {
    await show(tester, switch (type) {
      ShortlistType.todo => InboxPage(
        notes: FakeNoteDataAccess(),
        goals: FakeGoalDataAccess(),
        projects: FakeProjectDataAccess(),
        todos: todos,
        shortlist: shortlist,
        settings: settings,
        today: today,
      ),
      ShortlistType.strategy => goalsPage(),
      ShortlistType.subtask => projectsPage(),
      ShortlistType.routine => RoutinesPage(
        routines: routines,
        shortlist: shortlist,
        settings: settings,
        today: today,
      ),
    });
    if (type == ShortlistType.strategy) await tap(tester, find.text('My goal'));
    if (type == ShortlistType.subtask) {
      await tap(tester, find.text('My project'));
    }
    await tap(tester, find.text('My ${type.name}'));
  }

  final add = find.byTooltip('Add to the shortlist');
  final remove = find.byTooltip('Take off the shortlist');

  for (final type in ShortlistType.values) {
    group('for a ${type.name}', () {
      final id = type.name;

      testWidgets('adds and takes off, and shows which', (tester) async {
        await open(tester, type);
        expect(remove, findsNothing);
        await tap(tester, add);
        expect(shortlist[id]!.type, type);
        expect(add, findsNothing);
        await tap(tester, remove);
        expect(shortlist[id], isNull);
        expect(add, findsOneWidget);
      });

      testWidgets('shows that it is there already', (tester) async {
        shortlist.put(type, id, daysAgo: 2);
        await open(tester, type);
        expect(remove, findsOneWidget);
        expect(add, findsNothing);
      });

      testWidgets('can add one that dropped off', (tester) async {
        shortlist.put(type, id, daysAgo: 3);
        await open(tester, type);
        await tap(tester, add);
        expect(shortlist[id]!.daysLeft(today()), 3);
        expect(remove, findsOneWidget);
      });

      testWidgets('says so when it cannot be saved', (tester) async {
        shortlist.failing = true;
        await open(tester, type);
        await tap(tester, add);
        expect(
          find.text('That could not be saved. Try again.'),
          findsOneWidget,
        );
        expect(add, findsOneWidget);
      });

      testWidgets('says when it has less or more decay', (tester) async {
        shortlist.put(type, id, ownDays: 10);
        await open(tester, type);
        const less = 'Less decay: stays 10 days instead of 3';
        expect(find.text(less), findsOneWidget);
        await shortlist.setOwnDays(type, id, 1);
        await tester.pump();
        expect(
          find.text('More decay: stays 1 day instead of 3'),
          findsOneWidget,
        );
        await shortlist.setOwnDays(type, id, 3);
        await tester.pump();
        expect(find.textContaining(' decay: '), findsNothing);
        await shortlist.setOwnDays(type, id, 10);
        await tester.pump();
        expect(find.text(less), findsOneWidget);
        await tap(tester, remove);
        expect(find.textContaining(' decay: '), findsNothing);
      });

      testWidgets('says nothing about decay once it dropped off', (
        tester,
      ) async {
        shortlist.put(type, id, ownDays: 2, daysAgo: 2);
        await open(tester, type);
        expect(find.textContaining(' decay: '), findsNothing);
      });

      testWidgets('fits next to the title on a small phone', (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await open(tester, type);
        final title = find.text(
          'Edit ${type == ShortlistType.todo ? 'to-do' : id}',
        );
        expect(title.hitTestable(), findsOneWidget);
        expect(
          tester.getRect(title).right,
          lessThanOrEqualTo(tester.getRect(add).left),
        );
        expect(add.hitTestable(), findsOneWidget);
        expect(find.byTooltip('Delete').hitTestable(), findsOneWidget);
      });
    });
  }

  for (final (type, parent) in [
    (ShortlistType.strategy, 'My goal'),
    (ShortlistType.subtask, 'My project'),
  ]) {
    // Archived to-dos and routines have no edit page.
    testWidgets('is not shown on an archived ${type.name}', (tester) async {
      await items(type).archive(type.name);
      await show(
        tester,
        type == ShortlistType.strategy ? goalsPage() : projectsPage(),
      );
      await tap(tester, find.text(parent));
      await tap(tester, find.text('Archived'));
      await tap(tester, find.text('My ${type.name}'));
      expect(find.byTooltip('Put back'), findsOneWidget);
      expect(add, findsNothing);
      expect(remove, findsNothing);
    });
  }

  testWidgets('works when the goal or project is snoozed', (tester) async {
    setUpItems(parentsOnHold: true);
    for (final type in [ShortlistType.strategy, ShortlistType.subtask]) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, type);
      await tap(tester, add);
      expect(shortlist[type.name], isNotNull);
    }
  });

  testWidgets('goals and projects have none', (tester) async {
    for (final (page, title) in [
      (goalsPage(), 'My goal'),
      (projectsPage(), 'My project'),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await show(tester, page);
      await tap(tester, find.text(title));
      expect(find.byTooltip('Pin'), findsOneWidget);
      expect(add, findsNothing);
      await tap(tester, find.byIcon(Icons.edit_outlined));
      expect(find.byTooltip('Archive'), findsOneWidget);
      expect(add, findsNothing);
    }
  });

  testWidgets('keeps other changes on the page unsaved', (tester) async {
    await open(tester, ShortlistType.todo);
    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'New');
    await tap(tester, add);
    expect(todos['todo']!.title, 'My todo');
    expect(find.text('New'), findsOneWidget);
    await tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(todos['todo']!.title, 'New');
    expect(shortlist['todo'], isNotNull);
  });

  testWidgets('leaves nothing to save or discard', (tester) async {
    await open(tester, ShortlistType.routine);
    await tap(tester, add);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Edit routine'), findsNothing);
  });
}
