import 'package:collector/domain/day.dart';
import 'package:collector/domain/goal.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/project.dart';
import 'package:collector/domain/project_data_access.dart';
import 'package:collector/domain/strategy.dart';
import 'package:collector/ui/goal_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_goal_data_access.dart';
import 'fake_note_data_access.dart';
import 'fake_project_data_access.dart';
import 'fake_shortlist_data_access.dart';
import 'fake_strategy_data_access.dart';
import 'fake_subtask_data_access.dart';

/// Projects that fail to load.
class BrokenProjectDataAccess extends FakeProjectDataAccess {
  @override
  Stream<List<Project>> watchGoal(String goalId) =>
      Stream.error(StateError('disk is broken'));
}

void main() {
  final goal = Goal(
    id: 'goal',
    title: 'Get a job',
    snooze: false,
    pinned: false,
    archived: false,
    createdAt: DateTime.utc(2026, 12),
    lastEditedAt: DateTime.utc(2026, 12),
    openStrategies: 0,
    archivedStrategies: 0,
    nextCheckIn: null,
    linkedProjects: 0,
  );
  const linked = (id: 'goal', title: 'Get a job', archived: false);

  Project project(
    String title, {
    LinkedGoal? goal = linked,
    bool archived = false,
    bool snooze = false,
  }) => Project(
    id: title,
    title: title,
    goal: goal,
    endDate: Day(2026, 12, 24),
    snooze: snooze,
    pinned: false,
    archived: archived,
    createdAt: DateTime.utc(2026, 12),
    lastEditedAt: DateTime.utc(2026, 12),
    openSubtasks: 2,
    archivedSubtasks: 0,
    nextDueDate: null,
  );

  Strategy strategy(String title, {bool archived = false}) => Strategy(
    id: title,
    goalId: 'goal',
    title: title,
    status: StrategyStatus.notTried,
    outcome: null,
    notes: null,
    priority: Priority.none,
    checkInDate: null,
    archived: archived,
    createdAt: DateTime.utc(2026, 12),
    lastEditedAt: DateTime.utc(2026, 12),
  );

  final heading = find.text('Projects');
  Finder row(String title) => find.widgetWithText(ListTile, title);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> open(
    WidgetTester tester,
    ProjectDataAccess projects, [
    List<Strategy> strategies = const [],
  ]) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GoalPage(
          notes: FakeNoteDataAccess(),
          shortlist: FakeShortlistDataAccess(),
          goal: goal,
          goals: FakeGoalDataAccess([goal]),
          strategies: FakeStrategyDataAccess(strategies),
          projects: projects,
          subtasks: FakeSubtaskDataAccess(),
          today: () => Day(2026, 12, 25),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectOrder(WidgetTester tester, List<String> titles) {
    final tops = [
      for (final title in titles) tester.getTopLeft(find.text(title)).dy,
    ];
    expect(tops, [...tops]..sort());
  }

  testWidgets("only the goal's open projects are listed, by title, between the "
      'strategies and the archived ones', (tester) async {
    await open(
      tester,
      FakeProjectDataAccess([
        project('portfolio'),
        project('Courses', snooze: true),
        project('archived one', archived: true),
        project('no goal', goal: null),
        project('elsewhere', goal: (id: 'b', title: 'b', archived: false)),
      ]),
      [strategy('Ask friends'), strategy('Old', archived: true)],
    );
    expectOrder(tester, [
      'Ask friends',
      'Projects',
      'Courses',
      'portfolio',
      'Archived',
    ]);
    for (final title in ['archived one', 'no goal', 'elsewhere']) {
      expect(row(title), findsNothing);
    }
    expect(
      find.descendant(
        of: row('portfolio'),
        matching: find.textContaining('2 subtasks'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the heading shows only when there are any', (tester) async {
    final projects = FakeProjectDataAccess([
      project('portfolio', archived: true),
    ]);
    await open(tester, projects, [strategy('Ask friends')]);
    expect(heading, findsNothing);
    await projects.putBack('portfolio');
    await tester.pumpAndSettle();
    expect(heading, findsOneWidget);
  });

  testWidgets('without strategies, still says there are none', (tester) async {
    await open(tester, FakeProjectDataAccess([project('portfolio')]));
    expectOrder(tester, ['No open strategies', 'Projects', 'portfolio']);
  });

  testWidgets('one opens from here, and archiving it can be undone', (
    tester,
  ) async {
    final projects = FakeProjectDataAccess([project('portfolio')]);
    await open(tester, projects);
    await tap(tester, row('portfolio'));
    expect(find.widgetWithText(AppBar, 'portfolio'), findsOneWidget);
    expect(find.text('Goal: Get a job'), findsOneWidget);

    await tap(tester, find.byTooltip('Edit project'));
    await tap(tester, find.byTooltip('Archive'));
    expect(find.widgetWithText(AppBar, 'Get a job'), findsOneWidget);
    expect(heading, findsNothing);
    expect(find.text('Archived: portfolio'), findsOneWidget);
    await tap(tester, find.text('Undo'));
    expect(row('portfolio'), findsOneWidget);
    expect(projects['portfolio']!.archived, isFalse);
  });

  testWidgets('says so if they cannot be loaded', (tester) async {
    await open(tester, BrokenProjectDataAccess(), [strategy('Ask friends')]);
    expect(
      find.text('The strategies, projects and notes could not be loaded'),
      findsOneWidget,
    );
  });
}
