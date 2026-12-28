import 'dart:async';

import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/todo.dart';
import 'package:collector/ui/inbox_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_goal_data_access.dart';
import 'fake_note_data_access.dart';
import 'fake_project_data_access.dart';
import 'fake_settings_data_access.dart';
import 'fake_shortlist_data_access.dart';
import 'fake_todo_data_access.dart';

/// An archive that never arrives, or fails to.
class BrokenTodoDataAccess extends FakeTodoDataAccess {
  final archived = StreamController<List<Todo>>();

  @override
  Stream<List<Todo>> watchArchive() => archived.stream;
}

/// Archived at noon on [day] of December 2026, in the phone's time zone.
Todo todo(String id, {bool done = true, int day = 1, String? title}) => Todo(
  id: id,
  title: title ?? id,
  done: done,
  dueDate: Day(2026, 11, 30),
  priority: Priority.twoFlags,
  pinned: false,
  archived: true,
  createdAt: DateTime(2026, 11).toUtc(),
  lastEditedAt: DateTime(2026, 12, day, 12).toUtc(),
);

void main() {
  final archivePage = find.text('Archive');

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens the inbox, then the archive.
  Future<void> open(WidgetTester tester, FakeTodoDataAccess todos) async {
    await tester.pumpWidget(
      MaterialApp(
        home: InboxPage(
          notes: FakeNoteDataAccess(),
          goals: FakeGoalDataAccess(),
          projects: FakeProjectDataAccess(),
          shortlist: FakeShortlistDataAccess(),
          todos: todos,
          settings: FakeSettingsDataAccess(),
          today: () => Day(2026, 12, 25),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open archive'));
    // Not pumpAndSettle, which never ends while a progress circle turns.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(archivePage, findsOneWidget);
  }

  Finder inRow(String title, Finder finder) => find.descendant(
    of: find.ancestor(of: find.text(title), matching: find.byType(ListTile)),
    matching: finder,
  );

  testWidgets('shows progress, then says so if it cannot be loaded', (
    tester,
  ) async {
    final todos = BrokenTodoDataAccess();
    await open(tester, todos);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    todos.archived.addError(StateError('disk is broken'));
    await tester.pump();
    expect(find.text('Your archive could not be loaded'), findsOneWidget);
    expect(find.textContaining('disk is broken'), findsOneWidget);
  });

  testWidgets('says so when there is nothing in it', (tester) async {
    await open(tester, FakeTodoDataAccess());
    expect(find.text('Your archive is empty'), findsOneWidget);
  });

  testWidgets('lists the latest first', (tester) async {
    await open(
      tester,
      FakeTodoDataAccess([
        todo('middle', day: 5),
        todo('latest', day: 9),
        todo('oldest', day: 2),
      ]),
    );
    double top(String title) => tester.getTopLeft(find.text(title)).dy;
    expect(top('latest'), lessThan(top('middle')));
    expect(top('middle'), lessThan(top('oldest')));
  });

  testWidgets('ticked and hand-archived to-dos look different', (tester) async {
    await open(
      tester,
      FakeTodoDataAccess([
        todo('ticked', day: 25),
        todo('by hand', done: false, day: 23),
      ]),
    );
    expect(inRow('ticked', find.text('Done · Today')), findsOneWidget);
    expect(inRow('ticked', find.byIcon(Icons.check_circle)), findsOneWidget);
    expect(
      inRow('by hand', find.text('Archived · Wed, Dec 23')),
      findsOneWidget,
    );
    expect(inRow('by hand', find.byIcon(Icons.check_circle)), findsNothing);
  });

  testWidgets('putting back returns it to the inbox as open', (tester) async {
    final todos = FakeTodoDataAccess([todo('a'), todo('b')]);
    await open(tester, todos);
    await tap(tester, inRow('a', find.byTooltip('Put back in the inbox')));
    expect(todos.putBacks, [(id: 'a', undo: false)]);
    expect(find.widgetWithText(ListTile, 'a'), findsNothing);
    expect(find.widgetWithText(ListTile, 'b'), findsOneWidget);
    expect((todos['a']!.done, todos['a']!.archived), (false, false));
    expect(todos['a']!.priority, Priority.twoFlags);
    expect(todos['a']!.dueDate, Day(2026, 11, 30));

    await tap(tester, find.byType(BackButton));
    expect(archivePage, findsNothing);
    expect(find.widgetWithText(ListTile, 'a'), findsOneWidget);
  });

  testWidgets('deleting happens only after confirming', (tester) async {
    final todos = FakeTodoDataAccess([todo('a'), todo('b')]);
    await open(tester, todos);
    await tap(tester, inRow('a', find.byTooltip('Delete')));
    expect(find.text('Delete this to-do?'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(todos['a'], isNotNull);

    await tap(tester, inRow('a', find.byTooltip('Delete')));
    await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(todos['a'], isNull);
    expect(todos['b'], isNotNull);
    expect(find.widgetWithText(ListTile, 'a'), findsNothing);
  });

  testWidgets('a failed change keeps the to-do and says so', (tester) async {
    final todos = FakeTodoDataAccess([todo('a')])..failing = true;
    await open(tester, todos);
    await tap(tester, find.byTooltip('Put back in the inbox'));
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'a'), findsOneWidget);

    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'a'), findsOneWidget);
  });

  testWidgets('messages do not follow you to the inbox', (tester) async {
    await open(tester, FakeTodoDataAccess([todo('a')]));
    await tap(tester, find.byTooltip('Put back in the inbox'));
    expect(find.byType(SnackBar), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a very long title is cut to two lines', (tester) async {
    final long = 'long title ' * 1000;
    await open(
      tester,
      FakeTodoDataAccess([todo('long', title: long), todo('short')]),
    );
    expect(tester.takeException(), isNull);
    final oneLine = tester.getSize(find.text('short')).height;
    expect(tester.getSize(find.text(long)).height, oneLine * 2);
  });
}
