import 'package:collector/domain/day.dart';
import 'package:collector/domain/goal.dart';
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

/// Archived at noon on [day] of December 2026, in the phone's time zone.
Goal goal(
  String title, {
  int day = 1,
  bool snooze = false,
  int strategies = 0,
}) => Goal(
  id: title,
  title: title,
  snooze: snooze,
  pinned: false,
  archived: true,
  createdAt: DateTime(2026, 11).toUtc(),
  lastEditedAt: DateTime(2026, 12, day, 12).toUtc(),
  openStrategies: strategies,
  archivedStrategies: 0,
  nextCheckIn: null,
  linkedProjects: 0,
);

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens the Goals page, then its archive.
  Future<void> open(WidgetTester tester, FakeGoalDataAccess goals) async {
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
    await tap(tester, find.byTooltip('Open archive'));
    expect(find.widgetWithText(AppBar, 'Archive'), findsOneWidget);
  }

  Finder row(String title) => find.widgetWithText(ListTile, title);
  Finder inRow(String title, Finder finder) =>
      find.descendant(of: row(title), matching: finder);

  testWidgets('says so when there is nothing in it', (tester) async {
    await open(tester, FakeGoalDataAccess());
    expect(find.text('Your archive is empty'), findsOneWidget);
    expect(find.text('Goals you archive appear here.'), findsOneWidget);
  });

  testWidgets('lists the latest first', (tester) async {
    await open(
      tester,
      FakeGoalDataAccess([goal('older', day: 2), goal('latest', day: 25)]),
    );
    expect(
      tester.getTopLeft(row('latest')).dy,
      lessThan(tester.getTopLeft(row('older')).dy),
    );
    expect(inRow('latest', find.text('Archived · Today')), findsOneWidget);
  });

  testWidgets('putting back returns it to the goals as it was', (tester) async {
    final goals = FakeGoalDataAccess([goal('a', snooze: true), goal('b')]);
    await open(tester, goals);
    await tap(tester, inRow('a', find.byTooltip('Put back in the goals')));
    expect(row('a'), findsNothing);
    expect(row('b'), findsOneWidget);
    expect(find.text('Back in your goals: a'), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    expect(row('a'), findsOneWidget);
    expect(find.text('Snoozed'), findsOneWidget);
  });

  testWidgets('deleting says what goes with it, and only after confirming', (
    tester,
  ) async {
    final goals = FakeGoalDataAccess([goal('a', strategies: 2)]);
    await open(tester, goals);
    await tap(tester, find.byTooltip('Delete'));
    expect(find.text('Delete this goal?'), findsOneWidget);
    expect(
      find.textContaining('This also deletes its 2 strategies.'),
      findsOneWidget,
    );
    await tap(tester, find.text('Cancel'));
    expect(goals['a'], isNotNull);
    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(goals['a'], isNull);
    expect(find.text('Your archive is empty'), findsOneWidget);
  });
}
