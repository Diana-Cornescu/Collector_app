import 'dart:async';

import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/project.dart';
import 'package:collector/domain/subtask.dart';
import 'package:collector/domain/subtask_data_access.dart';
import 'package:collector/ui/projects_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_goal_data_access.dart';
import 'fake_note_data_access.dart';
import 'fake_project_data_access.dart';
import 'fake_settings_data_access.dart';
import 'fake_shortlist_data_access.dart';
import 'fake_subtask_data_access.dart';

/// A list that never arrives, or fails to.
class BrokenSubtaskDataAccess extends FakeSubtaskDataAccess {
  final subtasks = StreamController<ProjectSubtasks>();

  @override
  Stream<ProjectSubtasks> watchProject(String projectId) => subtasks.stream;
}

Project project(
  String title, {
  LinkedGoal? goal,
  Day? endDate,
  bool snooze = false,
}) => Project(
  id: title,
  title: title,
  goal: goal,
  endDate: endDate,
  snooze: snooze,
  pinned: false,
  archived: false,
  createdAt: DateTime.utc(2026, 12),
  lastEditedAt: DateTime.utc(2026, 12),
  openSubtasks: 0,
  archivedSubtasks: 0,
  nextDueDate: null,
);

Subtask subtask(
  String title, {
  String project = 'Paint',
  Priority priority = Priority.none,
  Day? dueDate,
  bool done = false,
  bool archived = false,
  int hour = 0,
}) => Subtask(
  id: title,
  projectId: project,
  title: title,
  done: done,
  dueDate: dueDate,
  priority: priority,
  archived: archived || done,
  createdAt: DateTime.utc(2026, 12, 1, hour),
  lastEditedAt: DateTime.utc(2026, 12, 1, hour),
);

void main() {
  /// Opens the Projects page, then [opened].
  Future<void> open(
    WidgetTester tester,
    FakeSubtaskDataAccess subtasks, [
    Project? opened,
  ]) async {
    opened ??= project('Paint');
    await tester.pumpWidget(
      MaterialApp(
        home: ProjectsPage(
          notes: FakeNoteDataAccess(),
          shortlist: FakeShortlistDataAccess(),
          settings: FakeSettingsDataAccess(),
          projects: FakeProjectDataAccess([opened, project('Other')]),
          subtasks: subtasks,
          goals: FakeGoalDataAccess(),
          today: () => Day(2026, 12, 25),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text(opened.title));
    // Not pumpAndSettle, which never ends while a progress circle turns.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text(opened.title),
      ),
      findsOneWidget,
    );
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final box = find.byType(TextField);
  final addButton = find.widgetWithIcon(IconButton, Icons.add);
  final heading = find.text('Archived');

  Finder row(String title) => find.widgetWithText(ListTile, title);
  Finder inRow(String title, Finder finder) =>
      find.descendant(of: row(title), matching: finder);
  Finder checkbox(String title) => inRow(title, find.byType(Checkbox));
  void expectOrder(WidgetTester tester, List<String> titles) {
    final tops = [
      for (final title in titles) tester.getTopLeft(find.text(title)).dy,
    ];
    expect(tops, [...tops]..sort());
  }

  group('above the list', () {
    Color? color(WidgetTester tester, String text) =>
        tester.widget<Text>(find.text(text)).style?.color;

    testWidgets('are the end date and goal', (tester) async {
      await open(
        tester,
        FakeSubtaskDataAccess(),
        project(
          'Paint',
          goal: (id: 'g', title: 'Nicer home', archived: false),
          endDate: Day(2026, 12, 25),
        ),
      );
      expect(find.text('Goal: Nicer home'), findsOneWidget);
      final red = Theme.of(tester.element(box)).colorScheme.error;
      expect(color(tester, 'End date: Today'), isNot(red));
    });

    testWidgets('is nothing without them', (tester) async {
      await open(tester, FakeSubtaskDataAccess());
      expect(find.textContaining('Goal:'), findsNothing);
      expect(find.textContaining('End date'), findsNothing);
    });

    testWidgets('a passed end date is red, unless snoozed', (tester) async {
      const text = 'End date: Thu, Dec 24';
      for (final snooze in [false, true]) {
        await tester.pumpWidget(const SizedBox());
        await open(
          tester,
          FakeSubtaskDataAccess(),
          project('Paint', endDate: Day(2026, 12, 24), snooze: snooze),
        );
        final red = Theme.of(tester.element(box)).colorScheme.error;
        expect(color(tester, text), snooze ? isNot(red) : red);
      }
    });

    testWidgets('an archived goal is marked', (tester) async {
      await open(
        tester,
        FakeSubtaskDataAccess(),
        project('Paint', goal: (id: 'g', title: 'Home', archived: true)),
      );
      expect(find.text('Goal: Home (archived)'), findsOneWidget);
    });
  });

  group('the list', () {
    testWidgets('shows progress, then says so if it cannot be loaded', (
      tester,
    ) async {
      final subtasks = BrokenSubtaskDataAccess();
      await open(tester, subtasks);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      subtasks.subtasks.addError(StateError('disk is broken'));
      await tester.pump();
      expect(
        find.text('The subtasks and notes could not be loaded'),
        findsOneWidget,
      );
      expect(find.textContaining('disk is broken'), findsOneWidget);
    });

    testWidgets('says so when there are no open subtasks', (tester) async {
      await open(
        tester,
        FakeSubtaskDataAccess([
          subtask('elsewhere', project: 'Other'),
          subtask('done', done: true),
        ]),
      );
      expect(find.text('No open subtasks'), findsOneWidget);
      expect(row('elsewhere'), findsNothing);
    });

    testWidgets('puts more flags first, then the first added', (tester) async {
      await open(
        tester,
        FakeSubtaskDataAccess([
          subtask('second', hour: 2),
          subtask('urgent', priority: Priority.twoFlags, hour: 3),
          subtask('first', hour: 1),
        ]),
      );
      expectOrder(tester, ['urgent', 'first', 'second']);
    });

    testWidgets('shows flags and due dates, red only when passed', (
      tester,
    ) async {
      await open(
        tester,
        FakeSubtaskDataAccess([
          subtask('plain'),
          subtask(
            'late',
            priority: Priority.twoFlags,
            dueDate: Day(2026, 12, 24),
          ),
          subtask('now', dueDate: Day(2026, 12, 25)),
        ]),
      );
      expect(inRow('plain', find.byIcon(Icons.flag)), findsNothing);
      expect(inRow('late', find.byIcon(Icons.flag)), findsNWidgets(2));
      final red = Theme.of(tester.element(row('late'))).colorScheme.error;
      Color? color(String text) =>
          tester.widget<Text>(find.text(text)).style?.color;
      expect(color('Thu, Dec 24'), red);
      expect(color('Today'), isNot(red));
    });
  });

  group('adding', () {
    testWidgets('needs only a title and keeps the keyboard', (tester) async {
      final subtasks = FakeSubtaskDataAccess();
      await open(tester, subtasks);
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.enterText(box, ' Buy\npaint ');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(row('Buy paint'), findsOneWidget);
      final added = subtasks.all.single;
      expect(added.projectId, 'Paint');
      expect((added.priority, added.dueDate), (Priority.none, null));
      expect(tester.widget<TextField>(box).controller!.text, isEmpty);
      expect(tester.testTextInput.isVisible, isTrue);
    });

    testWidgets('can include flags and a due date', (tester) async {
      final subtasks = FakeSubtaskDataAccess();
      await open(tester, subtasks);
      await tester.enterText(box, 'Buy paint');
      await tap(tester, find.byTooltip('No flags'));
      await tap(tester, find.byTooltip('Due date'));
      await tap(tester, find.text('28'));
      await tap(tester, find.text('OK'));
      await tap(tester, addButton);
      final added = subtasks.all.single;
      expect(
        (added.priority, added.dueDate),
        (Priority.oneFlag, Day(2026, 12, 28)),
      );
      expect(find.byTooltip('No flags'), findsOneWidget, reason: 'reset');
      expect(find.byType(InputChip), findsNothing, reason: 'reset');
    });

    testWidgets('does nothing without a title', (tester) async {
      final subtasks = FakeSubtaskDataAccess();
      await open(tester, subtasks);
      await tester.enterText(box, '  ');
      await tester.pump();
      expect(tester.widget<IconButton>(addButton).onPressed, isNull);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(subtasks.all, isEmpty);
    });

    testWidgets('keeps the text and says so when it fails', (tester) async {
      final subtasks = FakeSubtaskDataAccess()..failing = true;
      await open(tester, subtasks);
      await tester.enterText(box, 'Buy paint');
      await tester.pump();
      await tap(tester, addButton);
      expect(tester.widget<TextField>(box).controller!.text, 'Buy paint');
      expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    });
  });

  group('ticking', () {
    testWidgets('archives a subtask, and can be undone', (tester) async {
      final subtasks = FakeSubtaskDataAccess([subtask('a'), subtask('b')]);
      await open(tester, subtasks);
      expect(heading, findsNothing);
      await tap(tester, checkbox('a'));
      expect(row('a'), findsNothing);
      expect(row('b'), findsOneWidget);
      expect((subtasks['a']!.done, subtasks['a']!.archived), (true, true));
      expect(heading, findsOneWidget);

      await tap(tester, find.text('Undo'));
      expect(row('a'), findsOneWidget);
      expect((subtasks['a']!.done, subtasks['a']!.archived), (false, false));
      expect(heading, findsNothing);
    });

    testWidgets('that fails leaves it and says so', (tester) async {
      final subtasks = FakeSubtaskDataAccess([subtask('a')])..failing = true;
      await open(tester, subtasks);
      await tap(tester, checkbox('a'));
      expect(row('a'), findsOneWidget);
      expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    });
  });

  group('archived subtasks', () {
    testWidgets('are folded up until tapped, latest first', (tester) async {
      await open(
        tester,
        FakeSubtaskDataAccess([
          subtask('open'),
          subtask('older', done: true, hour: 2),
          subtask('latest', archived: true, hour: 9),
        ]),
      );
      expect(row('latest'), findsNothing);
      await tap(tester, heading);
      expectOrder(tester, ['open', 'latest', 'older']);
      await tap(tester, heading);
      expect(row('latest'), findsNothing);
    });

    testWidgets('look different when done or archived by hand', (tester) async {
      await open(
        tester,
        FakeSubtaskDataAccess([
          subtask('done', done: true, dueDate: Day(2026, 12, 24)),
          subtask('by hand', archived: true),
        ]),
      );
      await tap(tester, heading);
      expect(tester.widget<Checkbox>(checkbox('done')).value, isTrue);
      expect(checkbox('by hand'), findsNothing);
      expect(
        inRow('by hand', find.byIcon(Icons.archive_outlined)),
        findsOneWidget,
      );
      // No longer something to point out.
      final red = Theme.of(tester.element(row('done'))).colorScheme.error;
      final date = tester.widget<Text>(find.text('Thu, Dec 24'));
      expect(date.style?.color, isNot(red));
    });

    testWidgets('unticking puts one back, unchanged', (tester) async {
      final subtasks = FakeSubtaskDataAccess([
        subtask(
          'a',
          done: true,
          priority: Priority.oneFlag,
          dueDate: Day(2026, 12, 28),
        ),
      ]);
      await open(tester, subtasks);
      await tap(tester, heading);
      await tap(tester, checkbox('a'));
      expect(heading, findsNothing);
      expect(find.text('Put back: a'), findsOneWidget);
      final back = subtasks['a']!;
      expect((back.done, back.archived), (false, false));
      expect(
        (back.priority, back.dueDate),
        (Priority.oneFlag, Day(2026, 12, 28)),
      );
      expect(tester.widget<Checkbox>(checkbox('a')).value, isFalse);
    });
  });

  testWidgets('going back shows the projects, with the keyboard closed', (
    tester,
  ) async {
    await open(tester, FakeSubtaskDataAccess());
    await tester.tap(box);
    await tap(tester, find.byType(BackButton));
    expect(row('Other'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
