import 'package:collector/domain/goal.dart';
import 'package:collector/domain/pin_limit.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/project.dart';
import 'package:collector/domain/routine.dart';
import 'package:collector/domain/strategy.dart';
import 'package:collector/domain/subtask.dart';
import 'package:collector/domain/todo.dart';
import 'package:collector/ui/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_goal_data_access.dart';
import 'fake_note_data_access.dart';
import 'fake_pinnable_data_access.dart';
import 'fake_project_data_access.dart';
import 'fake_routine_data_access.dart';
import 'fake_settings_data_access.dart';
import 'fake_shortlist_data_access.dart';
import 'fake_strategy_data_access.dart';
import 'fake_subtask_data_access.dart';
import 'fake_todo_data_access.dart';

final time = DateTime.utc(2026, 12);

/// The tab of each type and what the type is called in messages.
const names = {
  PinnableType.todo: ('Inbox', 'to-dos'),
  PinnableType.goal: ('Goals', 'goals'),
  PinnableType.project: ('Projects', 'projects'),
  PinnableType.routine: ('Routines', 'routines'),
};

void main() {
  late FakeTodoDataAccess todos;
  late FakeGoalDataAccess goals;
  late FakeStrategyDataAccess strategies;
  late FakeProjectDataAccess projects;
  late FakeSubtaskDataAccess subtasks;
  late FakeRoutineDataAccess routines;

  FakePinnableDataAccess items(PinnableType type) => switch (type) {
    PinnableType.todo => todos,
    PinnableType.goal => goals,
    PinnableType.project => projects,
    PinnableType.routine => routines,
  };

  // One of each type with the id "a", and another with the id "b".
  setUp(() {
    todos = FakeTodoDataAccess([
      for (final id in ['a', 'b'])
        Todo(
          id: id,
          title: 'Item $id',
          done: false,
          dueDate: null,
          priority: Priority.none,
          pinned: false,
          archived: false,
          createdAt: time,
          lastEditedAt: time,
        ),
    ]);
    goals = FakeGoalDataAccess([
      for (final id in ['a', 'b'])
        Goal(
          id: id,
          title: 'Item $id',
          snooze: false,
          pinned: false,
          archived: false,
          createdAt: time,
          lastEditedAt: time,
          openStrategies: 1,
          archivedStrategies: 0,
          nextCheckIn: null,
          linkedProjects: 0,
        ),
    ]);
    strategies = FakeStrategyDataAccess([
      Strategy(
        id: 's',
        goalId: 'a',
        title: 'A strategy',
        status: StrategyStatus.trying,
        outcome: null,
        notes: null,
        priority: Priority.none,
        checkInDate: null,
        archived: false,
        createdAt: time,
        lastEditedAt: time,
      ),
    ]);
    projects = FakeProjectDataAccess([
      for (final id in ['a', 'b'])
        Project(
          id: id,
          title: 'Item $id',
          goal: null,
          endDate: null,
          snooze: false,
          pinned: false,
          archived: false,
          createdAt: time,
          lastEditedAt: time,
          openSubtasks: 1,
          archivedSubtasks: 0,
          nextDueDate: null,
        ),
    ], goals);
    subtasks = FakeSubtaskDataAccess([
      Subtask(
        id: 's',
        projectId: 'a',
        title: 'A subtask',
        done: false,
        dueDate: null,
        priority: Priority.none,
        archived: false,
        createdAt: time,
        lastEditedAt: time,
      ),
    ]);
    routines = FakeRoutineDataAccess([
      for (final id in ['a', 'b'])
        Routine(
          id: id,
          title: 'Item $id',
          lastDone: null,
          pinned: false,
          archived: false,
          createdAt: time,
          lastEditedAt: time,
        ),
    ]);
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens the page of item "a" from its tab.
  Future<void> open(WidgetTester tester, PinnableType type) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          notes: FakeNoteDataAccess(),
          shortlist: FakeShortlistDataAccess(),
          todos: todos,
          goals: goals,
          strategies: strategies,
          projects: projects,
          subtasks: subtasks,
          routines: routines,
          settings: FakeSettingsDataAccess(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tap(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(names[type]!.$1),
      ),
    );
    await tap(tester, find.text('Item a'));
  }

  final pin = find.byTooltip('Pin');
  final unpin = find.byTooltip('Unpin');

  bool isPinned(PinnableType type, [String id = 'a']) =>
      items(type)[id]!.pinned;

  for (final MapEntry(key: type, value: (_, plural)) in names.entries) {
    group('for $plural', () {
      testWidgets('pins and unpins, and shows which', (tester) async {
        await open(tester, type);
        expect(unpin, findsNothing);
        await tap(tester, pin);
        expect(isPinned(type), isTrue);
        expect(isPinned(type, 'b'), isFalse);
        expect(pin, findsNothing);
        await tap(tester, unpin);
        expect(isPinned(type), isFalse);
        expect(pin, findsOneWidget);
      });

      testWidgets('shows that an item is already pinned', (tester) async {
        await items(type).setPinned('a', true);
        await open(tester, type);
        expect(unpin, findsOneWidget);
        expect(pin, findsNothing);
      });

      testWidgets('explains the limit and changes nothing', (tester) async {
        await items(type).setPinned('b', true);
        items(type).maxPins = 1;
        await open(tester, type);
        await tap(tester, pin);
        final one = plural.substring(0, plural.length - 1);
        expect(
          find.text(
            'You can pin up to 1 $one. '
            'Unpin one, or raise the limit in Settings.',
          ),
          findsOneWidget,
        );
        expect(isPinned(type), isFalse);
        expect(pin, findsOneWidget);
      });

      testWidgets('says so when it cannot be saved', (tester) async {
        items(type).failing = true;
        await open(tester, type);
        await tap(tester, pin);
        expect(
          find.text('That could not be saved. Try again.'),
          findsOneWidget,
        );
        expect(isPinned(type), isFalse);
        expect(pin, findsOneWidget);
      });

      testWidgets('undoing an archive brings back the latest pin', (
        tester,
      ) async {
        final isOwnPage =
            type == PinnableType.goal || type == PinnableType.project;
        Future<void> archive() async {
          if (isOwnPage) await tap(tester, find.byIcon(Icons.edit_outlined));
          await tap(tester, find.byTooltip('Archive'));
          expect(items(type)['a']!.archived, isTrue);
          expect(isPinned(type), isFalse);
          await tap(tester, find.text('Undo'));
          expect(items(type)['a']!.archived, isFalse);
        }

        await open(tester, type);
        await tap(tester, pin);
        await archive();
        expect(isPinned(type), isTrue);

        await tap(tester, find.text('Item a'));
        await tap(tester, unpin);
        await archive();
        expect(isPinned(type), isFalse);
      });
    });
  }

  testWidgets('the message gives the current limit', (tester) async {
    await routines.setPinned('b', true);
    for (final id in ['c', 'd']) {
      await routines.add(id);
      await routines.setPinned(routines.all.last.id, true);
    }
    routines.maxPins = 3;
    await open(tester, PinnableType.routine);
    await tap(tester, pin);
    expect(find.textContaining('up to 3 routines.'), findsOneWidget);
  });

  testWidgets('at the highest limit, only unpinning is suggested', (
    tester,
  ) async {
    for (var i = 0; i < highestMaxPins; i++) {
      await todos.add('Other $i');
      await todos.setPinned(todos.all.last.id, true);
    }
    todos.maxPins = highestMaxPins;
    // Pinned ones come first, so scroll down to the one to open.
    await tester.binding.setSurfaceSize(const Size(400, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await open(tester, PinnableType.todo);
    await tap(tester, pin);
    expect(
      find.text('You can pin up to 10 to-dos. Unpin one first.'),
      findsOneWidget,
    );
  });

  testWidgets('keeps other changes on the page unsaved', (tester) async {
    await open(tester, PinnableType.todo);
    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'New');
    await tap(tester, find.byTooltip('No flags').last);
    await tap(tester, pin);
    expect(todos['a']!.title, 'Item a');
    expect(todos['a']!.pinned, isTrue);
    expect(find.text('New'), findsOneWidget);
    await tap(tester, find.widgetWithText(FilledButton, 'Save'));
    final saved = todos['a']!;
    expect(
      (saved.title, saved.priority, saved.pinned),
      ('New', Priority.oneFlag, true),
    );
  });

  testWidgets('pinning alone leaves nothing to save or discard', (
    tester,
  ) async {
    await open(tester, PinnableType.routine);
    await tap(tester, pin);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
          .onPressed,
      isNull,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Edit routine'), findsNothing);
  });

  testWidgets('undoing a tick brings back the pin', (tester) async {
    await todos.setPinned('a', true);
    await open(tester, PinnableType.todo);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(
      tester,
      find.descendant(
        of: find.widgetWithText(ListTile, 'Item a'),
        matching: find.byType(Checkbox),
      ),
    );
    expect((todos['a']!.done, todos['a']!.pinned), (true, false));
    await tap(tester, find.text('Undo'));
    expect((todos['a']!.done, todos['a']!.pinned), (false, true));
  });

  testWidgets('strategies and subtasks have none', (tester) async {
    await open(tester, PinnableType.goal);
    await tap(tester, find.text('A strategy'));
    expect(find.text('Edit strategy'), findsOneWidget);
    expect(pin, findsNothing);
    await tester.pumpWidget(const SizedBox());
    await open(tester, PinnableType.project);
    await tap(tester, find.text('A subtask'));
    expect(find.text('Edit subtask'), findsOneWidget);
    expect(pin, findsNothing);
  });
}
