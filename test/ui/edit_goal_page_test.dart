import 'package:collector/domain/day.dart';
import 'package:collector/domain/goal.dart';
import 'package:collector/ui/edit_goal_page.dart';
import 'package:collector/ui/goals_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_goal_data_access.dart';
import 'fake_note_data_access.dart';
import 'fake_project_data_access.dart';
import 'fake_settings_data_access.dart';
import 'fake_shortlist_data_access.dart';
import 'fake_strategy_data_access.dart';
import 'fake_subtask_data_access.dart';

void main() {
  Goal goal({
    bool snooze = false,
    int open = 0,
    int archived = 0,
    int projects = 0,
    int notes = 0,
  }) => Goal(
    id: 'a',
    title: 'Get a job',
    snooze: snooze,
    pinned: false,
    archived: false,
    createdAt: DateTime.utc(2026, 12),
    lastEditedAt: DateTime.utc(2026, 12),
    openStrategies: open,
    archivedStrategies: archived,
    nextCheckIn: null,
    linkedProjects: projects,
    linkedNotes: notes,
  );

  final editPage = find.widgetWithText(AppBar, 'Edit goal');
  final titleBox = find.widgetWithText(TextField, 'Title');
  final save = find.widgetWithText(FilledButton, 'Save');
  final snooze = find.byType(Switch);
  final goalsPage = find.widgetWithText(AppBar, 'Goals');
  final row = find.widgetWithText(ListTile, 'Get a job');

  late FakeGoalDataAccess goals;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String title) async {
    await tester.enterText(titleBox, title);
    await tester.pump();
  }

  /// Opens the Goals page, then its only goal, then the edit page.
  Future<void> open(WidgetTester tester, Goal original) async {
    goals = FakeGoalDataAccess([original]);
    await tester.pumpWidget(
      MaterialApp(
        home: GoalsPage(
          notes: FakeNoteDataAccess(),
          shortlist: FakeShortlistDataAccess(),
          settings: FakeSettingsDataAccess(),
          goals: goals,
          strategies: FakeStrategyDataAccess(),
          projects: FakeProjectDataAccess(),
          subtasks: FakeSubtaskDataAccess(),
          today: () => Day(2026, 12, 25),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, row);
    await tap(tester, find.byTooltip('Edit goal'));
    expect(editPage, findsOneWidget);
  }

  bool canSave(WidgetTester tester) =>
      tester.widget<FilledButton>(save).onPressed != null;

  testWidgets('renaming shows on the goal and in the list', (tester) async {
    await open(tester, goal());
    expect(tester.widget<TextField>(titleBox).controller!.text, 'Get a job');
    await type(tester, ' Find a\nnew job ');
    await tap(tester, save);
    expect(editPage, findsNothing);
    expect(find.widgetWithText(AppBar, 'Find a new job'), findsOneWidget);
    expect(goals['a']!.snooze, isFalse);

    // Editing again starts from the new title.
    await tap(tester, find.byTooltip('Edit goal'));
    expect(
      tester.widget<TextField>(titleBox).controller!.text,
      'Find a new job',
    );
    await tap(tester, find.byType(BackButton));
    await tap(tester, find.byType(BackButton));
    expect(find.widgetWithText(ListTile, 'Find a new job'), findsOneWidget);
  });

  testWidgets('snoozing moves the goal, and turning it off moves it back', (
    tester,
  ) async {
    await open(tester, goal());
    expect(tester.widget<Switch>(snooze).value, isFalse);
    await tap(tester, snooze);
    await tap(tester, save);
    await tap(tester, find.byType(BackButton));
    expect(find.text('Snoozed'), findsOneWidget);
    expect(row, findsOneWidget);

    await tap(tester, row);
    await tap(tester, find.byTooltip('Edit goal'));
    expect(tester.widget<Switch>(snooze).value, isTrue);
    await tap(tester, snooze);
    await tap(tester, save);
    await tap(tester, find.byType(BackButton));
    expect(find.text('Snoozed'), findsNothing);
    expect(row, findsOneWidget);
  });

  testWidgets('can save only when something changed and there is a title', (
    tester,
  ) async {
    await open(tester, goal());
    expect(canSave(tester), isFalse);
    await tap(tester, snooze);
    expect(canSave(tester), isTrue);
    await type(tester, ' ');
    expect(canSave(tester), isFalse);
    expect(find.text('A goal needs a title'), findsOneWidget);
    await tap(tester, snooze);
    await type(tester, 'Get a job ');
    expect(canSave(tester), isFalse);
  });

  testWidgets('leaving with changes asks first', (tester) async {
    final original = goal();
    await open(tester, original);
    await tap(tester, snooze);
    await tap(tester, find.byType(BackButton));
    expect(find.text('Discard your changes?'), findsOneWidget);
    await tap(tester, find.text('Discard'));
    expect(editPage, findsNothing);
    expect(goals['a'], original);
  });

  testWidgets('archiving returns to the goals and can be undone', (
    tester,
  ) async {
    await open(tester, goal(snooze: true));
    await tap(tester, find.byTooltip('Archive'));
    expect(goalsPage, findsOneWidget);
    expect(row, findsNothing);
    expect(goals['a']!.archived, isTrue);
    expect(find.text('Archived: Get a job'), findsOneWidget);
    await tap(tester, find.text('Undo'));
    expect(row, findsOneWidget);
    expect((goals['a']!.archived, goals['a']!.snooze), (false, true));
  });

  testWidgets('the message after archiving uses the new title', (tester) async {
    await open(tester, goal());
    await type(tester, 'Find a job');
    await tap(tester, save);
    await tap(tester, find.byTooltip('Edit goal'));
    await tap(tester, find.byTooltip('Archive'));
    expect(find.text('Archived: Find a job'), findsOneWidget);
  });

  for (final (open_, archived, text) in [
    (0, 0, null),
    (1, 0, 'This also deletes its 1 strategy.'),
    (3, 0, 'This also deletes its 3 strategies.'),
    (0, 1, 'This also deletes its 1 archived strategy.'),
    (2, 1, 'This also deletes its 3 strategies, archived ones included.'),
  ]) {
    testWidgets('deleting with $open_ open and $archived archived strategies', (
      tester,
    ) async {
      await open(tester, goal(open: open_, archived: archived));
      await tap(tester, find.byTooltip('Delete'));
      expect(find.text('Delete this goal?'), findsOneWidget);
      Finder inWindow(String text) => find.descendant(
        of: find.byType(AlertDialog),
        matching: find.textContaining(text),
      );
      expect(inWindow('Get a job'), findsOneWidget);
      expect(inWindow('This cannot be undone.'), findsOneWidget);
      if (text == null) {
        expect(inWindow('strateg'), findsNothing);
        expect(inWindow('project'), findsNothing);
      } else {
        expect(inWindow(text), findsOneWidget);
      }
    });
  }

  for (final (strategies, projects, text) in [
    (0, 1, 'Its project stays, without a goal. This cannot'),
    (0, 3, 'Its 3 projects stay, without a goal. This cannot'),
    (
      2,
      1,
      'This also deletes its 2 strategies. Its project stays, without a goal.',
    ),
  ]) {
    testWidgets('deleting with $strategies strategies says that $projects '
        'linked projects stay', (tester) async {
      await open(tester, goal(open: strategies, projects: projects));
      await tap(tester, find.byTooltip('Delete'));
      expect(find.textContaining(text), findsOneWidget);
    });
  }

  test('the delete window lists strategies, then projects, then notes', () {
    expect(goalDeleteWarning(goal()), null);
    expect(
      goalDeleteWarning(goal(notes: 2)),
      'Its 2 notes stay, in Miscellaneous notes.',
    );
    expect(
      goalDeleteWarning(goal(open: 1, projects: 1, notes: 1)),
      'This also deletes its 1 strategy. Its project stays, without a goal. '
      'Its note stays, in Miscellaneous notes.',
    );
  });

  testWidgets('deleting happens only after confirming', (tester) async {
    await open(tester, goal());
    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.text('Cancel'));
    expect(goals['a'], isNotNull);
    expect(editPage, findsOneWidget);
    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(goals['a'], isNull);
    expect(goalsPage, findsOneWidget);
    expect(find.text('Deleted: Get a job'), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('a failed archive stays on the page and says so', (tester) async {
    await open(tester, goal());
    goals.failing = true;
    await tap(tester, find.byTooltip('Archive'));
    expect(editPage, findsOneWidget);
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);
  });
}
