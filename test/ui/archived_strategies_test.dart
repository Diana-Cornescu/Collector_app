import 'package:collector/domain/day.dart';
import 'package:collector/domain/goal.dart';
import 'package:collector/domain/priority.dart';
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

  Strategy strategy(
    String title, {
    StrategyStatus status = StrategyStatus.closed,
    bool archived = true,
    int day = 1,
  }) => Strategy(
    id: title,
    goalId: 'goal',
    title: title,
    status: status,
    outcome: StrategyOutcome.mixed,
    notes: 'Why',
    priority: Priority.none,
    checkInDate: null,
    archived: archived,
    createdAt: DateTime.utc(2026, 12),
    lastEditedAt: DateTime.utc(2026, 12, day),
  );

  final heading = find.text('Archived');
  final editPage = find.widgetWithText(AppBar, 'Edit strategy');
  final save = find.widgetWithText(FilledButton, 'Save');
  Finder row(String title) => find.widgetWithText(ListTile, title);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<FakeStrategyDataAccess> open(
    WidgetTester tester,
    List<Strategy> all,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final strategies = FakeStrategyDataAccess(all);
    await tester.pumpWidget(
      MaterialApp(
        home: GoalPage(
          notes: FakeNoteDataAccess(),
          shortlist: FakeShortlistDataAccess(),
          goal: goal,
          goals: FakeGoalDataAccess([goal]),
          strategies: strategies,
          projects: FakeProjectDataAccess(),
          subtasks: FakeSubtaskDataAccess(),
          today: () => Day(2026, 12, 25),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return strategies;
  }

  testWidgets('the heading shows only when something is archived', (
    tester,
  ) async {
    final strategies = await open(tester, [
      strategy('a', archived: false, status: StrategyStatus.trying),
    ]);
    expect(heading, findsNothing);
    await strategies.archive('a');
    await tester.pumpAndSettle();
    expect(heading, findsOneWidget);
    expect(find.text('No open strategies'), findsOneWidget);
  });

  testWidgets('starts folded, and tapping opens and folds it', (tester) async {
    await open(tester, [
      strategy('open', archived: false, status: StrategyStatus.trying),
      strategy('older', day: 2),
      strategy('latest', day: 9),
      strategy('by hand', day: 1, status: StrategyStatus.notTried),
    ]);
    expect(row('open'), findsOneWidget);
    expect(row('latest'), findsNothing);

    await tap(tester, heading);
    final tops = [
      for (final title in ['open', 'latest', 'older', 'by hand'])
        tester.getTopLeft(row(title)).dy,
    ];
    expect(tops, [...tops]..sort());
    Finder status(String title, String text) =>
        find.descendant(of: row(title), matching: find.textContaining(text));
    expect(status('latest', 'Closed · Mixed'), findsOneWidget);
    expect(status('by hand', 'Not tried'), findsOneWidget);

    await tap(tester, heading);
    expect(row('latest'), findsNothing);
  });

  testWidgets('everything but the status can be edited', (tester) async {
    final strategies = await open(tester, [strategy('a')]);
    await tap(tester, heading);
    await tap(tester, row('a'));
    expect(editPage, findsOneWidget);
    expect(find.text('Closed'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Closed'), findsNothing);
    expect(find.widgetWithText(ChoiceChip, 'Trying'), findsNothing);
    expect(find.byTooltip('Archive'), findsNothing);

    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'b');
    await tester.enterText(find.widgetWithText(TextField, 'Notes'), 'New');
    await tester.pump();
    await tap(tester, find.widgetWithText(ChoiceChip, 'Worked'));
    await tap(tester, find.byTooltip('No flags'));
    await tap(tester, save);

    expect(editPage, findsNothing);
    expect(find.byType(SnackBar), findsNothing, reason: 'it was not moved');
    // Still unfolded.
    expect(row('b'), findsOneWidget);
    final saved = strategies['a']!;
    expect(
      (saved.outcome, saved.notes, saved.priority),
      (StrategyOutcome.worked, 'New', Priority.oneFlag),
    );
    expect((saved.status, saved.archived), (StrategyStatus.closed, true));
  });

  for (final (before, after) in [
    (StrategyStatus.closed, StrategyStatus.trying),
    (StrategyStatus.notTried, StrategyStatus.notTried),
    (StrategyStatus.trying, StrategyStatus.trying),
  ]) {
    testWidgets('putting back one that is ${before.name}', (tester) async {
      final strategies = await open(tester, [strategy('a', status: before)]);
      await tap(tester, heading);
      await tap(tester, row('a'));
      await tap(tester, find.byTooltip('Put back'));
      expect(editPage, findsNothing);
      expect(heading, findsNothing);
      expect(row('a'), findsOneWidget);
      expect(find.text('Put back: a'), findsOneWidget);
      final now = strategies['a']!;
      expect((now.status, now.archived), (after, false));
      expect(strategies.putBacks, [(id: 'a', undo: false)]);
      expect((now.outcome, now.notes), (StrategyOutcome.mixed, 'Why'));
    });
  }

  testWidgets('putting back with unsaved changes asks first', (tester) async {
    final strategies = await open(tester, [strategy('a')]);
    await tap(tester, heading);
    await tap(tester, row('a'));
    await tester.enterText(find.widgetWithText(TextField, 'Notes'), 'New');
    await tester.pump();
    await tap(tester, find.byTooltip('Put back'));
    expect(find.text('Discard your changes?'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(strategies['a']!.archived, isTrue);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('deleting happens only after confirming', (tester) async {
    final strategies = await open(tester, [strategy('a')]);
    await tap(tester, heading);
    await tap(tester, row('a'));
    await tap(tester, find.byTooltip('Delete'));
    expect(strategies['a'], isNotNull);
    await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(strategies['a'], isNull);
    expect(heading, findsNothing);
  });
}
