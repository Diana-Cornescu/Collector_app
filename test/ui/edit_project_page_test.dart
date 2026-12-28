import 'package:collector/domain/day.dart';
import 'package:collector/domain/goal.dart';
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

/// Goals that fail to load.
class BrokenGoalDataAccess extends FakeGoalDataAccess {
  @override
  Stream<List<Goal>> watchOpen() => Stream.error(StateError('disk is broken'));
}

void main() {
  Project project({
    LinkedGoal? goal,
    Day? endDate,
    bool snooze = false,
    int open = 0,
    int archived = 0,
  }) => Project(
    id: 'a',
    title: 'Paint',
    goal: goal,
    endDate: endDate,
    snooze: snooze,
    pinned: false,
    archived: false,
    createdAt: DateTime.utc(2026, 12),
    lastEditedAt: DateTime.utc(2026, 12),
    openSubtasks: open,
    archivedSubtasks: archived,
    nextDueDate: null,
  );

  Goal goal(String title, {bool snooze = false, bool archived = false}) => Goal(
    id: title,
    title: title,
    snooze: snooze,
    pinned: false,
    archived: archived,
    createdAt: DateTime.utc(2026, 12),
    lastEditedAt: DateTime.utc(2026, 12),
    openStrategies: 0,
    archivedStrategies: 0,
    nextCheckIn: null,
    linkedProjects: 0,
  );

  final editPage = find.widgetWithText(AppBar, 'Edit project');
  final titleBox = find.widgetWithText(TextField, 'Title');
  final save = find.widgetWithText(FilledButton, 'Save');
  final snooze = find.byType(Switch);
  final picker = find.byType(DropdownButtonFormField<String?>);
  final projectsPage = find.widgetWithText(AppBar, 'Projects');
  final row = find.widgetWithText(ListTile, 'Paint');

  late FakeProjectDataAccess projects;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String title) async {
    await tester.enterText(titleBox, title);
    await tester.pump();
  }

  Future<void> edit(WidgetTester tester) async {
    await tap(tester, find.byTooltip('Edit project'));
    expect(editPage, findsOneWidget);
  }

  /// Opens the Projects page, then its only project, then the edit page.
  Future<void> open(
    WidgetTester tester,
    Project original, [
    FakeGoalDataAccess? goals,
  ]) async {
    goals ??= FakeGoalDataAccess();
    projects = FakeProjectDataAccess([original], goals);
    await tester.pumpWidget(
      MaterialApp(
        home: ProjectsPage(
          notes: FakeNoteDataAccess(),
          shortlist: FakeShortlistDataAccess(),
          settings: FakeSettingsDataAccess(),
          projects: projects,
          subtasks: FakeSubtaskDataAccess(),
          goals: goals,
          today: () => Day(2026, 12, 25),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, row);
    await edit(tester);
  }

  bool canSave(WidgetTester tester) =>
      tester.widget<FilledButton>(save).onPressed != null;

  testWidgets('renaming shows on the project and in the list', (tester) async {
    await open(tester, project());
    await type(tester, ' Paint the\nhallway ');
    await tap(tester, save);
    expect(editPage, findsNothing);
    expect(find.widgetWithText(AppBar, 'Paint the hallway'), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    expect(find.widgetWithText(ListTile, 'Paint the hallway'), findsOneWidget);
  });

  testWidgets('the end date can be set and removed', (tester) async {
    await open(tester, project());
    await tap(tester, find.byTooltip('End date'));
    await tap(tester, find.text('28'));
    await tap(tester, find.text('OK'));
    await tap(tester, save);
    expect(projects['a']!.endDate, Day(2026, 12, 28));
    expect(find.text('End date: Mon, Dec 28'), findsOneWidget);

    await edit(tester);
    await tap(tester, find.byTooltip('Remove end date'));
    await tap(tester, save);
    expect(projects['a']!.endDate, isNull);
    expect(find.textContaining('End date'), findsNothing);
  });

  group('the goal', () {
    testWidgets('can be set and removed', (tester) async {
      await open(tester, project(), FakeGoalDataAccess([goal('Home')]));
      await tap(tester, picker);
      await tap(tester, find.text('Home').last);
      await tap(tester, save);
      expect(projects['a']!.goal?.id, 'Home');
      expect(find.text('Goal: Home'), findsOneWidget);

      await edit(tester);
      expect(
        find.descendant(of: picker, matching: find.text('Home')),
        findsOneWidget,
      );
      await tap(tester, picker);
      await tap(tester, find.text('None').last);
      await tap(tester, save);
      expect(projects['a']!.goal, isNull);
      expect(find.textContaining('Goal:'), findsNothing);
    });

    /// What the open picker offers, from top to bottom.
    List<String> offered(WidgetTester tester) => [
      for (final item in tester.widgetList<DropdownMenuItem<String?>>(
        find.descendant(
          of: find.byType(ListView).last,
          matching: find.byType(DropdownMenuItem<String?>),
        ),
      ))
        (item.child as Text).data!,
    ];

    testWidgets('is one of the open goals, in alphabetical order', (
      tester,
    ) async {
      await open(
        tester,
        project(),
        FakeGoalDataAccess([
          goal('cook'),
          goal('Archived', archived: true),
          goal('Bike', snooze: true),
          goal('art'),
        ]),
      );
      await tap(tester, picker);
      expect(offered(tester), ['None', 'art', 'Bike', 'cook']);
    });

    testWidgets('stays when it is archived', (tester) async {
      await open(
        tester,
        project(goal: (id: 'Old', title: 'Old', archived: true)),
        FakeGoalDataAccess([goal('Home'), goal('Old', archived: true)]),
      );
      expect(find.text('Old (archived)'), findsOneWidget);
      await type(tester, 'Paint it');
      await tap(tester, save);
      expect(projects['a']!.goal?.id, 'Old');

      // Can be chosen again after choosing another.
      await edit(tester);
      await tap(tester, picker);
      expect(offered(tester), ['None', 'Home', 'Old (archived)']);
      await tap(tester, find.text('Home').last);
      expect(canSave(tester), isTrue);
      await tap(tester, picker);
      await tap(tester, find.text('Old (archived)').last);
      expect(canSave(tester), isFalse);
    });

    testWidgets('stays when the goals cannot be loaded', (tester) async {
      await open(
        tester,
        project(goal: (id: 'Home', title: 'Home', archived: false)),
        BrokenGoalDataAccess(),
      );
      expect(find.text('Your goals could not be loaded'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(canSave(tester), isFalse);
    });

    testWidgets('fits with a very long title', (tester) async {
      final long = 'long title ' * 40;
      await open(tester, project(), FakeGoalDataAccess([goal(long)]));
      await tap(tester, picker);
      await tap(tester, find.text(long).last);
      expect(tester.takeException(), isNull);
      expect(canSave(tester), isTrue);
    });
  });

  testWidgets('snoozing moves the project, and turning it off moves it back', (
    tester,
  ) async {
    await open(tester, project());
    expect(find.text('Put this project on hold'), findsOneWidget);
    await tap(tester, snooze);
    await tap(tester, save);
    await tap(tester, find.byType(BackButton));
    expect(find.text('Snoozed'), findsOneWidget);
    expect(row, findsOneWidget);

    await tap(tester, row);
    await edit(tester);
    await tap(tester, snooze);
    await tap(tester, save);
    await tap(tester, find.byType(BackButton));
    expect(find.text('Snoozed'), findsNothing);
    expect(row, findsOneWidget);
  });

  testWidgets('can save only when something changed and there is a title', (
    tester,
  ) async {
    await open(tester, project(endDate: Day(2026, 12, 28)));
    expect(canSave(tester), isFalse);
    await tap(tester, find.byTooltip('Remove end date'));
    expect(canSave(tester), isTrue);
    await type(tester, ' ');
    expect(canSave(tester), isFalse);
    expect(find.text('A project needs a title'), findsOneWidget);
  });

  testWidgets('leaving with changes asks first', (tester) async {
    final original = project();
    await open(tester, original);
    await tap(tester, snooze);
    await tap(tester, find.byType(BackButton));
    expect(find.text('Discard your changes?'), findsOneWidget);
    await tap(tester, find.text('Discard'));
    expect(editPage, findsNothing);
    expect(projects['a'], original);
  });

  testWidgets('archiving returns to the projects and can be undone', (
    tester,
  ) async {
    await open(tester, project(snooze: true, endDate: Day(2026, 12, 28)));
    await tap(tester, find.byTooltip('Archive'));
    expect(projectsPage, findsOneWidget);
    expect(row, findsNothing);
    expect(projects['a']!.archived, isTrue);
    expect(find.text('Archived: Paint'), findsOneWidget);
    await tap(tester, find.text('Undo'));
    expect(row, findsOneWidget);
    final back = projects['a']!;
    expect(
      (back.archived, back.snooze, back.endDate),
      (false, true, Day(2026, 12, 28)),
    );
  });

  testWidgets('a failed archive stays on the page and says so', (tester) async {
    await open(tester, project());
    projects.failing = true;
    await tap(tester, find.byTooltip('Archive'));
    expect(editPage, findsOneWidget);
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);
  });

  for (final (open_, archived, text) in [
    (0, 0, null),
    (1, 0, 'This also deletes its 1 subtask.'),
    (0, 2, 'This also deletes its 2 archived subtasks.'),
    (2, 1, 'This also deletes its 3 subtasks, archived ones included.'),
  ]) {
    testWidgets('deleting with $open_ open and $archived archived subtasks', (
      tester,
    ) async {
      await open(tester, project(open: open_, archived: archived));
      await tap(tester, find.byTooltip('Delete'));
      expect(find.text('Delete this project?'), findsOneWidget);
      Finder inWindow(String text) => find.descendant(
        of: find.byType(AlertDialog),
        matching: find.textContaining(text),
      );
      expect(inWindow('Paint'), findsOneWidget);
      if (text == null) {
        expect(inWindow('subtask'), findsNothing);
      } else {
        expect(inWindow(text), findsOneWidget);
      }
    });
  }

  testWidgets('deleting happens only after confirming', (tester) async {
    await open(tester, project());
    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.text('Cancel'));
    expect(projects['a'], isNotNull);
    expect(editPage, findsOneWidget);
    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(projects['a'], isNull);
    expect(projectsPage, findsOneWidget);
    expect(find.text('Deleted: Paint'), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
  });
}
