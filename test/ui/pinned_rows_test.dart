import 'package:collector/domain/day.dart';
import 'package:collector/domain/goal.dart';
import 'package:collector/domain/pin_limit.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/project.dart';
import 'package:collector/domain/routine.dart';
import 'package:collector/domain/todo.dart';
import 'package:collector/ui/goals_page.dart';
import 'package:collector/ui/inbox_page.dart';
import 'package:collector/ui/projects_page.dart';
import 'package:collector/ui/routines_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_goal_data_access.dart';
import 'fake_note_data_access.dart';
import 'fake_pinnable_data_access.dart';
import 'fake_project_data_access.dart';
import 'fake_routine_data_access.dart';
import 'fake_settings_data_access.dart';
import 'fake_shortlist_data_access.dart';
import 'fake_strategy_data_access.dart';
import 'fake_subtask_data_access.dart';
import 'fake_todo_data_access.dart';

final today = Day(2026, 12, 25);

/// Later for each [n], so the order in a list follows from it.
DateTime at(int n) => DateTime.utc(2026, 12, 1, n);

// The usual order of every page below is a, b, c, d.

Todo todo(String id, int n, {Priority priority = Priority.none}) => Todo(
  id: id,
  title: id,
  done: false,
  dueDate: null,
  priority: priority,
  pinned: false,
  archived: false,
  createdAt: at(9 - n),
  lastEditedAt: at(0),
);

Goal goal(String id, {bool snooze = false, Day? nextCheckIn}) => Goal(
  id: id,
  title: id,
  snooze: snooze,
  pinned: false,
  archived: false,
  createdAt: at(0),
  lastEditedAt: at(0),
  openStrategies: 1,
  archivedStrategies: 0,
  nextCheckIn: nextCheckIn,
  linkedProjects: 0,
);

Project project(
  String id, {
  bool snooze = false,
  Day? nextDueDate,
  LinkedGoal? goal,
}) => Project(
  id: id,
  title: id,
  goal: goal,
  endDate: null,
  snooze: snooze,
  pinned: false,
  archived: false,
  createdAt: at(0),
  lastEditedAt: at(0),
  openSubtasks: 1,
  archivedSubtasks: 0,
  nextDueDate: nextDueDate,
);

Routine routine(String id, int n) => Routine(
  id: id,
  title: id,
  lastDone: at(n),
  pinned: false,
  archived: false,
  createdAt: at(0),
  lastEditedAt: at(0),
);

const ids = ['a', 'b', 'c', 'd'];

void main() {
  final settings = FakeSettingsDataAccess();

  Widget inbox(FakeTodoDataAccess todos) => InboxPage(
    notes: FakeNoteDataAccess(),
    goals: FakeGoalDataAccess(),
    projects: FakeProjectDataAccess(),
    shortlist: FakeShortlistDataAccess(),
    todos: todos,
    settings: settings,
    today: () => today,
  );
  Widget goalsPage(FakeGoalDataAccess goals, [FakeProjectDataAccess? all]) =>
      GoalsPage(
        notes: FakeNoteDataAccess(),
        shortlist: FakeShortlistDataAccess(),
        goals: goals,
        strategies: FakeStrategyDataAccess(),
        projects: all ?? FakeProjectDataAccess(),
        subtasks: FakeSubtaskDataAccess(),
        settings: settings,
        today: () => today,
      );
  Widget projectsPage(FakeProjectDataAccess projects) => ProjectsPage(
    notes: FakeNoteDataAccess(),
    shortlist: FakeShortlistDataAccess(),
    projects: projects,
    subtasks: FakeSubtaskDataAccess(),
    goals: FakeGoalDataAccess(),
    settings: settings,
    today: () => today,
  );
  Widget routinesPage(FakeRoutineDataAccess routines) => RoutinesPage(
    shortlist: FakeShortlistDataAccess(),
    routines: routines,
    settings: settings,
    today: () => today,
  );

  Future<void> show(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(MaterialApp(home: page));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// The titles of the rows, from top to bottom.
  List<String> shown(WidgetTester tester) => [
    for (final tile in tester.widgetList<ListTile>(find.byType(ListTile)))
      (tile.title! as Text).data!,
  ];

  Finder inRow(String title, Finder finder) => find.descendant(
    of: find.widgetWithText(ListTile, title),
    matching: finder,
  );
  final icon = find.byIcon(Icons.push_pin);

  /// The titles of the rows with a pin icon, from top to bottom.
  List<String> withIcon(WidgetTester tester) => [
    for (final title in shown(tester))
      if (inRow(title, icon).evaluate().isNotEmpty) title,
  ];

  for (final (type, make)
      in <(PinnableType, (FakePinnableDataAccess, Widget) Function())>[
        (
          PinnableType.todo,
          () {
            final todos = FakeTodoDataAccess([
              for (final (n, id) in ids.indexed) todo(id, n),
            ]);
            return (todos, inbox(todos));
          },
        ),
        (
          PinnableType.goal,
          () {
            final goals = FakeGoalDataAccess([for (final id in ids) goal(id)]);
            return (goals, goalsPage(goals));
          },
        ),
        (
          PinnableType.project,
          () {
            final projects = FakeProjectDataAccess([
              for (final id in ids) project(id),
            ]);
            return (projects, projectsPage(projects));
          },
        ),
        (
          PinnableType.routine,
          () {
            final routines = FakeRoutineDataAccess([
              for (final (n, id) in ids.indexed) routine(id, n),
            ]);
            return (routines, routinesPage(routines));
          },
        ),
      ]) {
    group('a pinned ${type.name}', () {
      testWidgets('is listed once at the top, with an icon', (tester) async {
        final (items, page) = make();
        await show(tester, page);
        expect(shown(tester), ids);
        expect(withIcon(tester), isEmpty);

        await items.pin('d');
        await items.pin('c');
        await tester.pump();
        expect(shown(tester), ['c', 'd', 'a', 'b']);
        expect(withIcon(tester), ['c', 'd']);
        expect(find.text('Pinned'), findsNothing);
      });

      testWidgets('goes back to its usual place when unpinned', (tester) async {
        final (items, page) = make();
        await items.pin('c');
        await show(tester, page);
        expect(shown(tester), ['c', 'a', 'b', 'd']);
        await items.unpin('c');
        await tester.pump();
        expect(shown(tester), ids);
        expect(withIcon(tester), isEmpty);
      });

      testWidgets('leaves typed text in the box', (tester) async {
        final (items, page) = make();
        await show(tester, page);
        await tester.enterText(find.byType(TextField), 'Half a tho');
        await items.pin('c');
        await tester.pump();
        expect(find.text('Half a tho'), findsOneWidget);
      });
    });
  }

  testWidgets('the icon is read out as "Pinned"', (tester) async {
    final todos = FakeTodoDataAccess([todo('a', 0)]);
    await todos.pin('a');
    await show(tester, inbox(todos));
    expect(find.bySemanticsLabel(RegExp('Pinned')), findsOneWidget);
  });

  testWidgets('the icon comes after flags and notices', (tester) async {
    final todos = FakeTodoDataAccess([
      todo('a', 0, priority: Priority.twoFlags),
    ]);
    await todos.pin('a');
    await show(tester, inbox(todos));
    double left(Finder finder) => tester.getTopLeft(finder).dx;
    expect(find.byIcon(Icons.flag), findsNWidgets(2));
    expect(left(icon), greaterThan(left(find.byIcon(Icons.flag).last)));

    final goals = FakeGoalDataAccess([goal('a', nextCheckIn: today)]);
    await goals.pin('a');
    await show(tester, goalsPage(goals));
    expect(left(icon), greaterThan(left(find.text('Check-in due'))));

    final projects = FakeProjectDataAccess([
      project('a', nextDueDate: Day(2026, 12, 1)),
    ]);
    await projects.pin('a');
    await show(tester, projectsPage(projects));
    expect(left(icon), greaterThan(left(find.text('Subtask overdue'))));
  });

  testWidgets('a long title with a notice still fits', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final long = 'long title ' * 100;
    final projects = FakeProjectDataAccess([
      project(long, nextDueDate: Day(2026, 12, 1)),
    ]);
    await projects.pin(long);
    await show(tester, projectsPage(projects));
    expect(tester.takeException(), isNull);
    expect(icon, findsOneWidget);
  });

  testWidgets('a snoozed one is first under "Snoozed"', (tester) async {
    double top(String text) => tester.getTopLeft(find.text(text)).dy;

    final goals = FakeGoalDataAccess([
      goal('a'),
      goal('b', snooze: true),
      goal('c', snooze: true),
    ]);
    await goals.pin('c');
    await show(tester, goalsPage(goals));
    expect(shown(tester), ['a', 'c', 'b']);
    expect(withIcon(tester), ['c']);
    expect(top('Snoozed'), inExclusiveRange(top('a'), top('c')));

    final projects = FakeProjectDataAccess([
      project('a'),
      project('b', snooze: true),
      project('c', snooze: true),
    ]);
    await projects.pin('c');
    await show(tester, projectsPage(projects));
    expect(shown(tester), ['a', 'c', 'b']);
    expect(withIcon(tester), ['c']);
    expect(top('Snoozed'), inExclusiveRange(top('a'), top('c')));
  });

  testWidgets('ticking a pinned to-do and undoing it works', (tester) async {
    final todos = FakeTodoDataAccess([todo('a', 0), todo('b', 1)]);
    await todos.pin('b');
    await show(tester, inbox(todos));
    await tap(tester, inRow('b', find.byType(Checkbox)));
    expect(shown(tester), ['a']);
    await tap(tester, find.text('Undo'));
    expect(shown(tester), ['b', 'a']);
    expect(withIcon(tester), ['b']);
  });

  testWidgets('a routine stays pinned when marked as done', (tester) async {
    final routines = FakeRoutineDataAccess([
      routine('a', 1),
      routine('b', 2),
      routine('c', 3),
    ]);
    await routines.pin('b');
    await routines.pin('c');
    await show(tester, routinesPage(routines));
    expect(shown(tester), ['b', 'c', 'a']);
    await tap(tester, inRow('b', find.byTooltip('Mark as done')));
    expect(shown(tester), ['c', 'b', 'a']);
    expect(withIcon(tester), ['c', 'b']);
    expect(inRow('b', find.text('Last done today')), findsOneWidget);
    await tap(tester, find.text('Undo'));
    expect(shown(tester), ['b', 'c', 'a']);
  });

  testWidgets('a goal keeps its projects in alphabetical order', (
    tester,
  ) async {
    const linked = (id: 'My goal', title: 'My goal', archived: false);
    final projects = FakeProjectDataAccess([
      project('a', goal: linked),
      project('b', goal: linked),
    ]);
    await projects.pin('b');
    await show(
      tester,
      goalsPage(FakeGoalDataAccess([goal('My goal')]), projects),
    );
    await tap(tester, find.text('My goal'));
    expect(shown(tester), ['a', 'b']);
    expect(withIcon(tester), ['b']);
  });
}
