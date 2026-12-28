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

void main() {
  late FakeTodoDataAccess todos;
  late Todo original;
  setUp(() {
    original = Todo(
      id: 'a',
      title: 'Buy milk',
      done: false,
      dueDate: Day(2026, 12, 28),
      priority: Priority.oneFlag,
      pinned: false,
      archived: false,
      createdAt: DateTime.utc(2026, 12),
      lastEditedAt: DateTime.utc(2026, 12),
    );
    todos = FakeTodoDataAccess([original]);
  });

  final editPage = find.text('Edit to-do');
  final titleBox = find.byType(TextField);
  final save = find.widgetWithText(FilledButton, 'Save');

  /// Opens the inbox, then the to-do called [title].
  Future<void> open(WidgetTester tester, {String title = 'Buy milk'}) async {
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
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
    expect(editPage, findsOneWidget);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> goBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  bool canSave(WidgetTester tester) =>
      tester.widget<FilledButton>(save).onPressed != null;

  testWidgets('shows the to-do as it is, with the keyboard closed', (
    tester,
  ) async {
    await open(tester);
    expect(tester.widget<TextField>(titleBox).controller!.text, 'Buy milk');
    expect(find.byTooltip('One flag'), findsOneWidget);
    expect(find.text('Mon, Dec 28'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('saves changes and returns to the inbox', (tester) async {
    await open(tester);
    await tester.enterText(titleBox, ' Buy oat\nmilk ');
    await tap(tester, find.byTooltip('One flag'));
    await tap(tester, find.byTooltip('Due date'));
    await tester.tap(find.text('30'));
    await tap(tester, find.text('OK'));
    await tap(tester, save);

    expect(editPage, findsNothing);
    expect(find.widgetWithText(ListTile, 'Buy oat milk'), findsOneWidget);
    expect(todos['a']!.priority, Priority.twoFlags);
    expect(todos['a']!.dueDate, Day(2026, 12, 30));
  });

  testWidgets('can remove the due date', (tester) async {
    await open(tester);
    await tap(tester, find.byTooltip('Remove due date'));
    await tap(tester, save);
    expect(todos['a']!.dueDate, isNull);
  });

  testWidgets('can save only when something changed and there is a title', (
    tester,
  ) async {
    await open(tester);
    expect(canSave(tester), isFalse);
    for (final (text, expected) in [
      ('Buy oat milk', true),
      ('  ', false),
      ('Buy milk', false),
      ('Buy milk ', false),
    ]) {
      await tester.enterText(titleBox, text);
      await tester.pump();
      expect(canSave(tester), expected, reason: '"$text"');
    }
    await tester.enterText(titleBox, '');
    await tester.pump();
    expect(find.text('A to-do needs a title'), findsOneWidget);
  });

  testWidgets('a failed save keeps the changes and says so', (tester) async {
    await open(tester);
    await tester.enterText(titleBox, 'Buy oat milk');
    await tester.pump();
    todos.failing = true;
    await tap(tester, save);
    expect(editPage, findsOneWidget);
    expect(find.text('Buy oat milk'), findsOneWidget);
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    expect(todos['a'], original);

    todos.failing = false;
    await tap(tester, save);
    expect(todos['a']!.title, 'Buy oat milk');
  });

  group('leaving', () {
    testWidgets('without changes does not ask', (tester) async {
      await open(tester);
      await goBack(tester);
      expect(editPage, findsNothing);
      expect(todos['a'], original);
    });

    for (final (name, leave) in [
      ('with the phone', goBack),
      ('with the arrow', (WidgetTester t) => tap(t, find.byType(BackButton))),
    ]) {
      testWidgets('$name asks first when there are changes', (tester) async {
        await open(tester);
        await tester.enterText(titleBox, 'Buy oat milk');
        await tester.pump();

        await leave(tester);
        expect(find.text('Discard your changes?'), findsOneWidget);
        await tap(tester, find.text('Cancel'));
        expect(editPage, findsOneWidget);
        expect(find.text('Buy oat milk'), findsOneWidget);

        await leave(tester);
        await tap(tester, find.text('Discard'));
        expect(editPage, findsNothing);
        expect(todos['a'], original);
      });
    }

    testWidgets('does not open the keyboard in the inbox', (tester) async {
      await open(tester);
      await goBack(tester);
      await tap(tester, find.byType(TextField));
      expect(tester.testTextInput.isVisible, isTrue);
      await tap(tester, find.text('Buy milk'));
      expect(tester.testTextInput.isVisible, isFalse);
      await goBack(tester);
      expect(tester.testTextInput.isVisible, isFalse);
    });
  });

  group('delete', () {
    testWidgets('happens only after confirming', (tester) async {
      await open(tester);
      await tap(tester, find.byTooltip('Delete'));
      expect(find.text('Delete this to-do?'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.textContaining('Buy milk'),
        ),
        findsOneWidget,
      );
      await tap(tester, find.text('Cancel'));
      expect(todos['a'], original);
      expect(editPage, findsOneWidget);

      await tap(tester, find.byTooltip('Delete'));
      await goBack(tester);
      expect(todos['a'], original, reason: 'going back is not a yes');

      await tap(tester, find.byTooltip('Delete'));
      await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
      expect(todos['a'], isNull);
      expect(editPage, findsNothing);
      expect(find.text('Your inbox is empty'), findsOneWidget);
      expect(find.text('Undo'), findsNothing);
    });

    testWidgets('says so and stays when it fails', (tester) async {
      await open(tester);
      todos.failing = true;
      await tap(tester, find.byTooltip('Delete'));
      await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
      expect(todos['a'], original);
      expect(editPage, findsOneWidget);
      expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    });
  });

  group('archive', () {
    testWidgets('does not ask, and can be undone', (tester) async {
      await open(tester);
      await tap(tester, find.byTooltip('Archive'));
      expect(editPage, findsNothing);
      expect((todos['a']!.done, todos['a']!.archived), (false, true));
      await tap(tester, find.text('Undo'));
      expect(todos['a']!.archived, isFalse);
      expect(todos.putBacks, [(id: 'a', undo: true)]);
      expect(find.widgetWithText(ListTile, 'Buy milk'), findsOneWidget);
    });

    testWidgets('asks before dropping unsaved changes', (tester) async {
      await open(tester);
      await tester.enterText(titleBox, 'Buy oat milk');
      await tester.pump();
      await tap(tester, find.byTooltip('Archive'));
      expect(find.text('Discard your changes?'), findsOneWidget);
      await tap(tester, find.text('Cancel'));
      expect(todos['a'], original);
      await tap(tester, find.byTooltip('Archive'));
      await tap(tester, find.text('Discard'));
      expect(todos['a']!.archived, isTrue);
      expect(todos['a']!.title, 'Buy milk');
    });
  });

  testWidgets('a very long title is shown whole and fits', (tester) async {
    final long = '${'long title ' * 300}end';
    await todos.edit(
      'a',
      title: long,
      priority: original.priority,
      dueDate: original.dueDate,
    );
    await open(tester, title: long);
    expect(tester.widget<TextField>(titleBox).controller!.text, long);
    await tap(tester, find.byTooltip('Delete'));
    expect(tester.takeException(), isNull);
    expect(find.widgetWithText(FilledButton, 'Delete').hitTestable(), findsOne);
  });
}
