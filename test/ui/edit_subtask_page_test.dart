import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/project.dart';
import 'package:collector/domain/subtask.dart';
import 'package:collector/ui/project_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_goal_data_access.dart';
import 'fake_note_data_access.dart';
import 'fake_project_data_access.dart';
import 'fake_shortlist_data_access.dart';
import 'fake_subtask_data_access.dart';

void main() {
  final project = Project(
    id: 'project',
    title: 'Paint the hallway',
    goal: null,
    endDate: null,
    snooze: false,
    pinned: false,
    archived: false,
    createdAt: DateTime.utc(2026, 12),
    lastEditedAt: DateTime.utc(2026, 12),
    openSubtasks: 1,
    archivedSubtasks: 0,
    nextDueDate: null,
  );

  Subtask subtask({bool done = false, bool archived = false}) => Subtask(
    id: 'a',
    projectId: 'project',
    title: 'Buy paint',
    done: done,
    dueDate: Day(2026, 12, 28),
    priority: Priority.oneFlag,
    archived: archived,
    createdAt: DateTime.utc(2026, 12),
    lastEditedAt: DateTime.utc(2026, 12),
  );

  final editPage = find.widgetWithText(AppBar, 'Edit subtask');
  final titleBox = find.widgetWithText(TextField, 'Title');
  final save = find.widgetWithText(FilledButton, 'Save');
  final heading = find.text('Archived');
  Finder row(String title) => find.widgetWithText(ListTile, title);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens the project's page, then [opened].
  Future<FakeSubtaskDataAccess> open(
    WidgetTester tester,
    Subtask opened,
  ) async {
    final subtasks = FakeSubtaskDataAccess([opened]);
    await tester.pumpWidget(
      MaterialApp(
        home: ProjectPage(
          notes: FakeNoteDataAccess(),
          shortlist: FakeShortlistDataAccess(),
          project: project,
          projects: FakeProjectDataAccess([project]),
          subtasks: subtasks,
          goals: FakeGoalDataAccess(),
          today: () => Day(2026, 12, 25),
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (opened.archived) await tap(tester, heading);
    await tap(tester, row(opened.title));
    expect(editPage, findsOneWidget);
    return subtasks;
  }

  testWidgets('every field is saved, in the same project', (tester) async {
    final subtasks = await open(tester, subtask());
    await tester.enterText(titleBox, ' Buy white\npaint ');
    await tap(tester, find.byTooltip('One flag'));
    await tap(tester, find.byTooltip('Due date'));
    await tap(tester, find.text('30'));
    await tap(tester, find.text('OK'));
    await tap(tester, save);

    expect(editPage, findsNothing);
    expect(row('Buy white paint'), findsOneWidget);
    final saved = subtasks['a']!;
    expect(
      (saved.projectId, saved.priority, saved.dueDate),
      ('project', Priority.twoFlags, Day(2026, 12, 30)),
    );
  });

  testWidgets('the flags and due date can be cleared', (tester) async {
    final subtasks = await open(tester, subtask());
    await tap(tester, find.byTooltip('One flag'));
    await tap(tester, find.byTooltip('Two flags'));
    await tap(tester, find.byTooltip('Remove due date'));
    await tap(tester, save);
    final saved = subtasks['a']!;
    expect((saved.priority, saved.dueDate), (Priority.none, null));
  });

  testWidgets('a blank title cannot be saved', (tester) async {
    await open(tester, subtask());
    await tester.enterText(titleBox, '  ');
    await tester.pump();
    expect(find.text('A subtask needs a title'), findsOneWidget);
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
  });

  testWidgets('a failed save keeps the changes and says so', (tester) async {
    final subtasks = await open(tester, subtask());
    await tester.enterText(titleBox, 'Buy white paint');
    await tester.pump();
    subtasks.failing = true;
    await tap(tester, save);
    expect(editPage, findsOneWidget);
    expect(find.text('Buy white paint'), findsOneWidget);
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);
  });

  testWidgets('leaving with changes asks first', (tester) async {
    final subtasks = await open(tester, subtask());
    await tester.enterText(titleBox, 'Buy white paint');
    await tester.pump();
    await tap(tester, find.byType(BackButton));
    expect(find.textContaining('this subtask'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(find.text('Buy white paint'), findsOneWidget);

    await tap(tester, find.byType(BackButton));
    await tap(tester, find.text('Discard'));
    expect(editPage, findsNothing);
    expect(subtasks['a']!.title, 'Buy paint');
  });

  testWidgets('archiving does not tick it, and can be undone', (tester) async {
    final subtasks = await open(tester, subtask());
    await tap(tester, find.byTooltip('Archive'));
    expect(editPage, findsNothing);
    expect(find.text('Archived: Buy paint'), findsOneWidget);
    expect(heading, findsOneWidget);
    expect((subtasks['a']!.done, subtasks['a']!.archived), (false, true));

    await tap(tester, find.text('Undo'));
    expect(heading, findsNothing);
    expect(row('Buy paint'), findsOneWidget);
    expect(subtasks['a']!.archived, isFalse);
    expect(subtasks.putBacks, [(id: 'a', undo: true)]);
  });

  for (final (name, done) in [('ticked', true), ('archived by hand', false)]) {
    group('one that was $name', () {
      testWidgets('can be edited and stays archived', (tester) async {
        final subtasks = await open(
          tester,
          subtask(done: done, archived: true),
        );
        await tester.enterText(titleBox, 'Buy white paint');
        await tester.pump();
        await tap(tester, save);
        expect(editPage, findsNothing);
        // Still unfolded.
        expect(row('Buy white paint'), findsOneWidget);
        expect((subtasks['a']!.done, subtasks['a']!.archived), (done, true));
      });

      testWidgets('can be put back, unchanged', (tester) async {
        final subtasks = await open(
          tester,
          subtask(done: done, archived: true),
        );
        await tap(tester, find.byTooltip('Put back'));
        expect(editPage, findsNothing);
        expect(heading, findsNothing);
        expect(find.text('Put back: Buy paint'), findsOneWidget);
        final back = subtasks['a']!;
        expect((back.done, back.archived), (false, false));
        expect(subtasks.putBacks, [(id: 'a', undo: false)]);
        expect(
          (back.priority, back.dueDate),
          (Priority.oneFlag, Day(2026, 12, 28)),
        );
      });
    });
  }

  for (final archived in [false, true]) {
    testWidgets(
      'deleting ${archived ? 'an archived' : 'an open'} one happens only '
      'after confirming',
      (tester) async {
        final subtasks = await open(tester, subtask(archived: archived));
        await tap(tester, find.byTooltip('Delete'));
        expect(find.text('Delete this subtask?'), findsOneWidget);
        await tap(tester, find.text('Cancel'));
        expect(subtasks['a'], isNotNull);

        await tap(tester, find.byTooltip('Delete'));
        await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
        expect(subtasks['a'], isNull);
        expect(editPage, findsNothing);
        expect(find.text('No open subtasks'), findsOneWidget);
        expect(heading, findsNothing);
        expect(find.text('Undo'), findsNothing);
      },
    );
  }
}
