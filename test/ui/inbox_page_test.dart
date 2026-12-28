import 'dart:async';

import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/todo.dart';
import 'package:collector/ui/capture_bar.dart';
import 'package:collector/ui/inbox_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_goal_data_access.dart';
import 'fake_note_data_access.dart';
import 'fake_project_data_access.dart';
import 'fake_settings_data_access.dart';
import 'fake_shortlist_data_access.dart';
import 'fake_todo_data_access.dart';

/// A list that never arrives, or fails to.
class BrokenTodoDataAccess extends FakeTodoDataAccess {
  final inbox = StreamController<List<Todo>>();

  @override
  Stream<List<Todo>> watchInbox() => inbox.stream;
}

Todo todo(
  String id, {
  String? title,
  Day? dueDate,
  Priority priority = Priority.none,
  int hour = 0,
}) => Todo(
  id: id,
  title: title ?? id,
  done: false,
  dueDate: dueDate,
  priority: priority,
  pinned: false,
  archived: false,
  createdAt: DateTime.utc(2026, 12, 1, hour),
  lastEditedAt: DateTime.utc(2026, 12, 1, hour),
);

void main() {
  var today = Day(2026, 12, 25);
  setUp(() => today = Day(2026, 12, 25));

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
          today: () => today,
        ),
      ),
    );
    await tester.pump();
  }

  Finder checkbox(String title) => find.descendant(
    of: find.ancestor(of: find.text(title), matching: find.byType(ListTile)),
    matching: find.byType(Checkbox),
  );

  Color? colorOf(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style?.color;

  testWidgets('shows progress until the list arrives', (tester) async {
    await open(tester, BrokenTodoDataAccess());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('says so when the list cannot be loaded', (tester) async {
    final todos = BrokenTodoDataAccess();
    await open(tester, todos);
    todos.inbox.addError(StateError('disk is broken'));
    await tester.pump();
    expect(find.text('Your to-dos could not be loaded'), findsOneWidget);
    expect(find.textContaining('disk is broken'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('says so when there is nothing in it', (tester) async {
    await open(tester, FakeTodoDataAccess());
    expect(find.text('Your inbox is empty'), findsOneWidget);
  });

  testWidgets('lists open to-dos in inbox order', (tester) async {
    await open(
      tester,
      FakeTodoDataAccess([
        todo('old', hour: 1),
        todo('new', hour: 2),
        todo('urgent', priority: Priority.twoFlags),
      ]),
    );
    double top(String title) => tester.getTopLeft(find.text(title)).dy;
    expect(top('urgent'), lessThan(top('new')));
    expect(top('new'), lessThan(top('old')));
  });

  testWidgets('shows zero, one or two flags', (tester) async {
    await open(
      tester,
      FakeTodoDataAccess([
        for (final priority in Priority.values)
          todo(priority.name, priority: priority),
      ]),
    );
    for (final priority in Priority.values) {
      expect(
        find.descendant(
          of: find.ancestor(
            of: find.text(priority.name),
            matching: find.byType(ListTile),
          ),
          matching: find.byIcon(Icons.flag),
        ),
        findsNWidgets(priority.flags),
      );
    }
  });

  testWidgets('shows due dates, with only passed ones in red', (tester) async {
    await open(
      tester,
      FakeTodoDataAccess([
        todo('a', dueDate: Day(2026, 12, 24)),
        todo('b', dueDate: Day(2026, 12, 25)),
        todo('c', dueDate: Day(2026, 12, 26)),
        todo('d', dueDate: Day(2026, 12, 28)),
        todo('e', dueDate: Day(2027, 1, 3)),
        todo('f'),
      ]),
    );
    final red = Theme.of(tester.element(find.text('a'))).colorScheme.error;
    expect(colorOf(tester, 'Thu, Dec 24'), red);
    for (final date in ['Today', 'Tomorrow', 'Mon, Dec 28', 'Jan 3, 2027']) {
      expect(find.text(date), findsOneWidget, reason: date);
      expect(colorOf(tester, date), isNot(red), reason: date);
    }
  });

  testWidgets('works out overdue again when the app is reopened', (
    tester,
  ) async {
    await open(
      tester,
      FakeTodoDataAccess([todo('a', dueDate: Day(2026, 12, 25))]),
    );
    expect(find.text('Today'), findsOneWidget);

    today = Day(2026, 12, 26);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(find.text('Today'), findsNothing);
    expect(
      colorOf(tester, 'Fri, Dec 25'),
      Theme.of(tester.element(find.text('a'))).colorScheme.error,
    );
  });

  testWidgets('cuts a very long title to two lines', (tester) async {
    final long = 'long title ' * 1000;
    await open(
      tester,
      FakeTodoDataAccess([todo('long', title: long), todo('short')]),
    );
    expect(tester.takeException(), isNull);
    final oneLine = tester.getSize(find.text('short')).height;
    expect(tester.getSize(find.text(long)).height, oneLine * 2);
  });

  testWidgets('ticking removes a to-do, and undo brings it back', (
    tester,
  ) async {
    final todos = FakeTodoDataAccess([todo('a'), todo('b')]);
    await open(tester, todos);
    await tester.tap(checkbox('a'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'a'), findsNothing);
    expect(find.widgetWithText(ListTile, 'b'), findsOneWidget);
    expect((todos['a']!.done, todos['a']!.archived), (true, true));

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'a'), findsOneWidget);
    expect((todos['a']!.done, todos['a']!.archived), (false, false));
    expect(todos.putBacks, [(id: 'a', undo: true)]);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('undo goes away by itself after a few seconds', (tester) async {
    await open(tester, FakeTodoDataAccess([todo('a')]));
    await tester.tap(checkbox('a'));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('undo is for the last one when ticking several', (tester) async {
    final todos = FakeTodoDataAccess([todo('a'), todo('b')]);
    await open(tester, todos);
    await tester.tap(checkbox('a'));
    await tester.pumpAndSettle();
    await tester.tap(checkbox('b'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(todos['a']!.done, isTrue);
    expect(todos['b']!.done, isFalse);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('the undo message does not cover the capture box', (
    tester,
  ) async {
    await open(tester, FakeTodoDataAccess([todo('a')]));
    await tester.tap(checkbox('a'));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.byType(SnackBar)).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(CaptureBar)).dy),
    );
  });

  testWidgets('says so and keeps the to-do when ticking fails', (tester) async {
    final todos = FakeTodoDataAccess([todo('a')])..failing = true;
    await open(tester, todos);
    await tester.tap(checkbox('a'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'a'), findsOneWidget);
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('builds only the rows on screen out of 1,000', (tester) async {
    await open(
      tester,
      FakeTodoDataAccess([
        for (var i = 0; i < 1000; i++) todo('$i', title: 'to-do $i'),
      ]),
    );
    expect(find.byType(ListTile).evaluate().length, inInclusiveRange(5, 40));
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, -3000),
      5000,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(ListTile).evaluate().length, inInclusiveRange(5, 40));
  });
}
