import 'package:collector/domain/day.dart';
import 'package:collector/domain/project.dart';
import 'package:collector/ui/projects_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_goal_data_access.dart';
import 'fake_note_data_access.dart';
import 'fake_project_data_access.dart';
import 'fake_settings_data_access.dart';
import 'fake_shortlist_data_access.dart';
import 'fake_subtask_data_access.dart';

/// Archived at noon on [day] of December 2026, in the phone's time zone.
Project project(
  String title, {
  int day = 1,
  bool snooze = false,
  int subtasks = 0,
}) => Project(
  id: title,
  title: title,
  goal: null,
  endDate: null,
  snooze: snooze,
  pinned: false,
  archived: true,
  createdAt: DateTime(2026, 11).toUtc(),
  lastEditedAt: DateTime(2026, 12, day, 12).toUtc(),
  openSubtasks: subtasks,
  archivedSubtasks: 0,
  nextDueDate: null,
);

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens the Projects page, then its archive.
  Future<void> open(WidgetTester tester, FakeProjectDataAccess projects) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ProjectsPage(
          notes: FakeNoteDataAccess(),
          shortlist: FakeShortlistDataAccess(),
          settings: FakeSettingsDataAccess(),
          projects: projects,
          subtasks: FakeSubtaskDataAccess(),
          goals: FakeGoalDataAccess(),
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
    await open(tester, FakeProjectDataAccess());
    expect(find.text('Your archive is empty'), findsOneWidget);
    expect(find.text('Projects you archive appear here.'), findsOneWidget);
  });

  testWidgets('lists the latest first', (tester) async {
    await open(
      tester,
      FakeProjectDataAccess([
        project('older', day: 2),
        project('latest', day: 25),
      ]),
    );
    expect(
      tester.getTopLeft(row('latest')).dy,
      lessThan(tester.getTopLeft(row('older')).dy),
    );
    expect(inRow('latest', find.text('Archived · Today')), findsOneWidget);
  });

  testWidgets('putting back returns it to the projects as it was', (
    tester,
  ) async {
    await open(
      tester,
      FakeProjectDataAccess([project('a', snooze: true), project('b')]),
    );
    await tap(tester, inRow('a', find.byTooltip('Put back in the projects')));
    expect(row('a'), findsNothing);
    expect(row('b'), findsOneWidget);
    expect(find.text('Back in your projects: a'), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    expect(row('a'), findsOneWidget);
    expect(find.text('Snoozed'), findsOneWidget);
  });

  testWidgets('deleting says what goes with it, and only after confirming', (
    tester,
  ) async {
    final projects = FakeProjectDataAccess([project('a', subtasks: 2)]);
    await open(tester, projects);
    await tap(tester, find.byTooltip('Delete'));
    expect(find.text('Delete this project?'), findsOneWidget);
    expect(
      find.textContaining('This also deletes its 2 subtasks.'),
      findsOneWidget,
    );
    await tap(tester, find.text('Cancel'));
    expect(projects['a'], isNotNull);
    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(projects['a'], isNull);
    expect(find.text('Your archive is empty'), findsOneWidget);
  });
}
