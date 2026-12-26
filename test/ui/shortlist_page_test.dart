import 'dart:async';

import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/routine.dart';
import 'package:collector/domain/shortlist.dart';
import 'package:collector/domain/strategy.dart';
import 'package:collector/domain/subtask.dart';
import 'package:collector/domain/todo.dart';
import 'package:collector/ui/decay_circle.dart';
import 'package:collector/ui/shortlist_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'come_back.dart';
import 'fake_routine_data_access.dart';
import 'fake_settings_data_access.dart';
import 'fake_shortlist_data_access.dart';
import 'fake_strategy_data_access.dart';
import 'fake_subtask_data_access.dart';
import 'fake_todo_data_access.dart';

/// A shortlist that never arrives, or fails to.
class BrokenShortlistDataAccess extends FakeShortlistDataAccess {
  final list = StreamController<List<ShortlistEntry>>();

  @override
  Stream<List<ShortlistEntry>> watch() => list.stream;
}

final time = DateTime.utc(2026, 11);

// Every item has its title as its id.
Todo todo(String title, {Day? due, Priority priority = Priority.none}) => Todo(
  id: title,
  title: title,
  done: false,
  dueDate: due,
  priority: priority,
  pinned: true,
  archived: false,
  createdAt: time,
  lastEditedAt: time,
);

Strategy strategy(String title, {Day? checkIn}) => Strategy(
  id: title,
  goalId: 'goal',
  title: title,
  status: StrategyStatus.trying,
  outcome: StrategyOutcome.mixed,
  notes: 'Every morning',
  priority: Priority.oneFlag,
  checkInDate: checkIn,
  archived: false,
  createdAt: time,
  lastEditedAt: time,
);

Subtask subtask(String title, {Day? due}) => Subtask(
  id: title,
  projectId: 'project',
  title: title,
  done: false,
  dueDate: due,
  priority: Priority.twoFlags,
  archived: false,
  createdAt: time,
  lastEditedAt: time,
);

Routine routine(String title, {int? day}) => Routine(
  id: title,
  title: title,
  lastDone: day == null ? null : DateTime(2026, 12, day, 9).toUtc(),
  pinned: true,
  archived: false,
  createdAt: time,
  lastEditedAt: time,
);

void main() {
  late FakeTodoDataAccess todos;
  late FakeStrategyDataAccess strategies;
  late FakeSubtaskDataAccess subtasks;
  late FakeRoutineDataAccess routines;
  late FakeShortlistDataAccess shortlist;

  void setUpItems({
    List<Todo> todo = const [],
    List<Strategy> strategy = const [],
    List<Subtask> subtask = const [],
    List<Routine> routine = const [],
    Map<String, String> parents = const {},
  }) {
    todos = FakeTodoDataAccess(todo);
    strategies = FakeStrategyDataAccess(strategy);
    subtasks = FakeSubtaskDataAccess(subtask);
    routines = FakeRoutineDataAccess(routine);
    shortlist = FakeShortlistDataAccess([
      todos,
      strategies,
      subtasks,
      routines,
    ], parents);
  }

  /// One of each type, all on the shortlist.
  void setUpOneOfEach() {
    setUpItems(
      todo: [todo('Buy milk', due: Day(2026, 12, 26))],
      strategy: [strategy('Water daily', checkIn: Day(2026, 12, 28))],
      subtask: [subtask('Order the wood', due: Day(2026, 12, 24))],
      routine: [routine('Do the laundry', day: 20)],
      parents: {
        'Water daily': 'Grow vegetables',
        'Order the wood': 'Build a garden bed',
      },
    );
    shortlist
      ..put(ShortlistType.todo, 'Buy milk')
      ..put(ShortlistType.strategy, 'Water daily')
      ..put(ShortlistType.subtask, 'Order the wood')
      ..put(ShortlistType.routine, 'Do the laundry');
  }

  setUp(setUpItems);

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ShortlistPage(
          shortlist: shortlist,
          todos: todos,
          strategies: strategies,
          subtasks: subtasks,
          routines: routines,
          settings: FakeSettingsDataAccess(),
          today: () => Day.of(shortlist.now),
        ),
      ),
    );
    await tester.pump();
  }

  Finder row(String title) => find.widgetWithText(ListTile, title);
  Finder inRow(String title, Finder what) =>
      find.descendant(of: row(title), matching: what);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// The titles of the rows, from top to bottom.
  List<String> shown(WidgetTester tester) => [
    for (final tile in tester.widgetList<ListTile>(find.byType(ListTile)))
      (tile.title! as Text).data!,
  ];

  Finder circle(String title) => inRow(title, find.byTooltip('Change decay'));

  /// What screen readers say for the circle in a row.
  String spoken(WidgetTester tester, String title) =>
      tester.getSemantics(inRow(title, find.byType(DecayCircle))).label;

  /// How full the circle in a row is.
  double fullness(WidgetTester tester, String title) => tester
      .widget<CircularProgressIndicator>(
        inRow(title, find.byType(CircularProgressIndicator)),
      )
      .value!;

  group('shows', () {
    testWidgets('a to-do with its due date', (tester) async {
      setUpOneOfEach();
      await open(tester);
      expect(inRow('Buy milk', find.text('To-do,')), findsOneWidget);
      expect(inRow('Buy milk', find.text('due tomorrow')), findsOneWidget);
      expect(inRow('Buy milk', find.byType(Checkbox)), findsOneWidget);
    });

    testWidgets('a strategy with its goal, check-in and flags', (tester) async {
      setUpOneOfEach();
      await open(tester);
      final row = 'Water daily';
      expect(
        inRow(row, find.text('Strategy of Grow vegetables,')),
        findsOneWidget,
      );
      expect(inRow(row, find.text('check-in Mon, Dec 28')), findsOneWidget);
      expect(inRow(row, find.byIcon(Icons.flag)), findsOneWidget);
      expect(inRow(row, find.byType(Checkbox)), findsOneWidget);
    });

    testWidgets('a subtask with its project, due date and flags', (
      tester,
    ) async {
      setUpOneOfEach();
      await open(tester);
      final row = 'Order the wood';
      expect(
        inRow(row, find.text('Subtask of Build a garden bed,')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Text>(inRow(row, find.text('due Thu, Dec 24')))
            .style!
            .color,
        Theme.of(tester.element(find.text(row))).colorScheme.error,
      );
      expect(inRow(row, find.byIcon(Icons.flag)), findsNWidgets(2));
    });

    testWidgets('a routine with when it was last done', (tester) async {
      setUpOneOfEach();
      await open(tester);
      final row = 'Do the laundry';
      expect(inRow(row, find.text('Routine,')), findsOneWidget);
      expect(inRow(row, find.text('last done 5 days ago')), findsOneWidget);
    });

    testWidgets('only the type when there is no date', (tester) async {
      setUpItems(
        todo: [todo('Buy milk')],
        strategy: [strategy('Water daily')],
        parents: {'Water daily': 'Grow vegetables'},
      );
      shortlist
        ..put(ShortlistType.todo, 'Buy milk')
        ..put(ShortlistType.strategy, 'Water daily');
      await open(tester);
      expect(inRow('Buy milk', find.text('To-do')), findsOneWidget);
      expect(find.text('Strategy of Grow vegetables'), findsOneWidget);
    });

    testWidgets('no pins, no days in words and no box', (tester) async {
      setUpOneOfEach();
      await open(tester);
      expect(find.byIcon(Icons.push_pin), findsNothing);
      expect(find.textContaining('left'), findsNothing);
      expect(find.byType(TextField), findsNothing);
    });
  });

  testWidgets('lists the fewest days left first', (tester) async {
    setUpItems(
      todo: [
        for (final title in ['new', 'old', 'long', 'gone', 'other'])
          todo(title),
      ],
    );
    shortlist
      ..put(ShortlistType.todo, 'new')
      ..put(ShortlistType.todo, 'long', ownDays: 10, daysAgo: 5)
      ..put(ShortlistType.todo, 'gone', daysAgo: 3)
      ..put(ShortlistType.todo, 'old', daysAgo: 2);
    await open(tester);
    expect(shown(tester), ['old', 'new', 'long']);
  });

  testWidgets("the circle empties by the item's own days", (tester) async {
    setUpItems(todo: [todo('full'), todo('usual'), todo('own')]);
    shortlist
      ..put(ShortlistType.todo, 'full')
      ..put(ShortlistType.todo, 'usual', daysAgo: 1)
      ..put(ShortlistType.todo, 'own', ownDays: 7, daysAgo: 3);
    await open(tester);
    expect(fullness(tester, 'full'), 1);
    expect(fullness(tester, 'usual'), closeTo(2 / 3, 0.001));
    expect(fullness(tester, 'own'), closeTo(4 / 7, 0.001));
  });

  testWidgets('screen readers get the days left', (tester) async {
    setUpItems(todo: [todo('last'), todo('full')]);
    shortlist
      ..put(ShortlistType.todo, 'last', daysAgo: 2)
      ..put(ShortlistType.todo, 'full');
    await open(tester);
    expect(spoken(tester, 'last'), '1 day left');
    expect(spoken(tester, 'full'), '3 days left');
  });

  testWidgets('works out the days again on return to the app', (tester) async {
    setUpItems(todo: [todo('last'), todo('full')]);
    shortlist
      ..put(ShortlistType.todo, 'last', daysAgo: 2)
      ..put(ShortlistType.todo, 'full');
    await open(tester);
    shortlist.now = DateTime(2026, 12, 26, 12);
    await comeBack(tester);
    expect(shown(tester), ['full']);
    expect(fullness(tester, 'full'), closeTo(2 / 3, 0.001));

    shortlist.now = DateTime(2026, 12, 28, 12);
    await comeBack(tester);
    expect(find.text('Your shortlist is empty'), findsOneWidget);
  });

  testWidgets('the circle has the days left inside', (tester) async {
    setUpItems(todo: [todo('less'), todo('more'), todo('usual')]);
    shortlist
      ..put(ShortlistType.todo, 'less', ownDays: 30)
      ..put(ShortlistType.todo, 'more', ownDays: 2, daysAgo: 1)
      ..put(ShortlistType.todo, 'usual', daysAgo: 1);
    await open(tester);
    Finder number(String title, int days) =>
        find.descendant(of: circle(title), matching: find.text('$days'));
    expect(number('less', 30), findsOneWidget);
    expect(number('more', 1), findsOneWidget);
    expect(number('usual', 2), findsOneWidget);
    // The rest is only said by screen readers.
    expect(spoken(tester, 'less'), '30 days left, less decay');
    expect(spoken(tester, 'more'), '1 day left, more decay');
    expect(spoken(tester, 'usual'), '2 days left');

    shortlist
      ..defaultDays = 10
      ..emit();
    await tester.pump();
    expect(number('usual', 9), findsOneWidget);
  });

  testWidgets('the number stays inside the circle with very large text', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    setUpItems(todo: [todo('a')]);
    shortlist.put(ShortlistType.todo, 'a', ownDays: 30);
    await open(tester);
    final number = tester.getRect(
      find.descendant(of: circle('a'), matching: find.text('30')),
    );
    final ring = tester.getRect(
      inRow('a', find.byType(CircularProgressIndicator)),
    );
    expect(ring.contains(number.topLeft), isTrue);
    expect(ring.contains(number.bottomRight), isTrue);
  });

  group('the window', () {
    final window = find.byType(AlertDialog);
    Finder inWindow(String text) =>
        find.descendant(of: window, matching: find.text(text));
    final fewer = find.byTooltip('Fewer days');
    final more = find.byTooltip('More days');
    bool isOn(WidgetTester tester, Finder button) =>
        tester
            .widget<ButtonStyleButton>(
              find.ancestor(
                of: button,
                matching: find.bySubtype<ButtonStyleButton>(),
              ),
            )
            .onPressed !=
        null;
    bool isIconOn(WidgetTester tester, Finder button) =>
        tester
            .widget<IconButton>(
              find.ancestor(of: button, matching: find.byType(IconButton)),
            )
            .onPressed !=
        null;

    /// Opens the window of a to-do called "Buy milk".
    Future<void> openWindow(
      WidgetTester tester, {
      int daysAgo = 0,
      int? ownDays,
      DateTime? resetAt,
    }) async {
      setUpItems(todo: [todo('Buy milk')]);
      shortlist.put(
        ShortlistType.todo,
        'Buy milk',
        daysAgo: daysAgo,
        ownDays: ownDays,
        resetAt: resetAt,
      );
      await open(tester);
      await tap(tester, circle('Buy milk'));
    }

    testWidgets('opens for each type', (tester) async {
      setUpOneOfEach();
      await open(tester);
      for (final title in [
        'Buy milk',
        'Water daily',
        'Order the wood',
        'Do the laundry',
      ]) {
        await tap(tester, circle(title));
        expect(inWindow(title), findsOneWidget);
        await tap(tester, more);
        expect(shortlist[title]!.ownDays, 4);
        await tap(tester, inWindow('Done'));
        expect(window, findsNothing);
      }
    });

    testWidgets('says how many days are left and that it follows the setting', (
      tester,
    ) async {
      await openWindow(tester, daysAgo: 1);
      expect(inWindow('2 days left'), findsOneWidget);
      expect(inWindow('3'), findsOneWidget);
      expect(inWindow('The default'), findsOneWidget);
      expect(isOn(tester, inWindow('Use the default')), isFalse);
    });

    testWidgets('says one day, and that the item has its own days', (
      tester,
    ) async {
      await openWindow(tester, daysAgo: 4, ownDays: 5);
      expect(inWindow('1 day left'), findsOneWidget);
      expect(inWindow('5'), findsOneWidget);
      expect(inWindow('The default is 3'), findsOneWidget);
      expect(isOn(tester, inWindow('Use the default')), isTrue);
    });

    testWidgets('changes the days, and back to the default', (tester) async {
      await openWindow(tester);
      await tap(tester, more);
      expect(shortlist['Buy milk']!.ownDays, 4);
      expect(inWindow('4 days left'), findsOneWidget);
      await tap(tester, fewer);
      await tap(tester, fewer);
      expect(shortlist['Buy milk']!.ownDays, 2);
      await tap(tester, inWindow('Use the default'));
      expect(shortlist['Buy milk']!.ownDays, isNull);
      expect(inWindow('3 days left'), findsOneWidget);
    });

    testWidgets('stops at 1 and 30 days', (tester) async {
      await openWindow(tester, ownDays: 2);
      await tap(tester, fewer);
      expect(isIconOn(tester, fewer), isFalse);
      expect(isIconOn(tester, more), isTrue);
      await tester.pumpWidget(const SizedBox());
      await openWindow(tester, ownDays: 29);
      await tap(tester, more);
      expect(isIconOn(tester, fewer), isTrue);
      expect(isIconOn(tester, more), isFalse);
    });

    testWidgets('days that ran out can be raised until it is closed', (
      tester,
    ) async {
      await openWindow(tester, daysAgo: 2);
      await tap(tester, fewer);
      expect(inWindow('No days left'), findsOneWidget);
      expect(row('Buy milk'), findsNothing);
      await tap(tester, more);
      expect(inWindow('1 day left'), findsOneWidget);
      expect(row('Buy milk'), findsOneWidget);
    });

    testWidgets('resets the decay once', (tester) async {
      await openWindow(tester, daysAgo: 2);
      await tap(tester, inWindow('Reset decay'));
      expect(inWindow('3 days left'), findsOneWidget);
      expect(fullness(tester, 'Buy milk'), 1);
      expect(isOn(tester, inWindow('Decay was reset')), isFalse);
      expect(inWindow('Reset decay'), findsNothing);
    });

    testWidgets('cannot reset the decay a second time', (tester) async {
      await openWindow(
        tester,
        daysAgo: 4,
        resetAt: DateTime(2026, 12, 24, 12).toUtc(),
      );
      expect(inWindow('2 days left'), findsOneWidget);
      expect(isOn(tester, inWindow('Decay was reset')), isFalse);
    });

    testWidgets('takes the item off and closes', (tester) async {
      await openWindow(tester);
      await tap(tester, inWindow('Take off the shortlist'));
      expect(window, findsNothing);
      expect(row('Buy milk'), findsNothing);
      expect(todos['Buy milk']!.archived, isFalse);
    });

    testWidgets('stays open and says so when a change cannot be saved', (
      tester,
    ) async {
      await openWindow(tester);
      shortlist.failing = true;
      for (final button in [
        more,
        inWindow('Reset decay'),
        inWindow('Take off the shortlist'),
      ]) {
        await tap(tester, button);
        expect(inWindow('That could not be saved. Try again.'), findsOneWidget);
        expect(inWindow('3 days left'), findsOneWidget);
      }
      shortlist.failing = false;
      await tap(tester, more);
      expect(inWindow('That could not be saved. Try again.'), findsNothing);
      expect(inWindow('4 days left'), findsOneWidget);
    });

    testWidgets('fits on a small phone with a long title', (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final long = 'long title ' * 1000;
      setUpItems(todo: [todo(long)]);
      shortlist.put(ShortlistType.todo, long);
      await open(tester);
      await tap(tester, circle(long));
      await tester.ensureVisible(inWindow('Take off the shortlist'));
      await tester.pumpAndSettle();
      await tap(tester, inWindow('Take off the shortlist'));
      expect(shortlist[long], isNull);
    });
  });

  testWidgets('follows the decay setting, except items with their own days', (
    tester,
  ) async {
    setUpItems(todo: [todo('usual'), todo('own')]);
    shortlist
      ..put(ShortlistType.todo, 'usual', daysAgo: 2)
      ..put(ShortlistType.todo, 'own', daysAgo: 2, ownDays: 4);
    await open(tester);
    expect(shown(tester), ['usual', 'own']);
    shortlist
      ..defaultDays = 2
      ..emit();
    await tester.pump();
    expect(shown(tester), ['own']);
    expect(fullness(tester, 'own'), 0.5);
    shortlist
      ..defaultDays = 8
      ..emit();
    await tester.pumpAndSettle();
    expect(shown(tester), ['own', 'usual']);
    expect(fullness(tester, 'usual'), 0.75);
  });

  group('finishing', () {
    for (final title in ['Buy milk', 'Order the wood']) {
      testWidgets('ticking $title takes it off, with undo', (tester) async {
        setUpOneOfEach();
        await open(tester);
        await tap(tester, inRow(title, find.byType(Checkbox)));
        expect(row(title), findsNothing);
        await tap(tester, find.text('Undo'));
        expect(row(title), findsOneWidget);
        expect([...todos.putBacks, ...subtasks.putBacks].single, (
          id: title,
          undo: true,
        ));
      });
    }

    testWidgets('marking a routine takes it off, with undo', (tester) async {
      setUpOneOfEach();
      final before = routines['Do the laundry']!.lastDone;
      await open(tester);
      await tap(tester, find.byTooltip('Mark as done'));
      expect(row('Do the laundry'), findsNothing);
      expect(routines['Do the laundry']!.archived, isFalse);
      await tap(tester, find.text('Undo'));
      expect(row('Do the laundry'), findsOneWidget);
      expect(routines['Do the laundry']!.lastDone, before);
    });

    testWidgets('says so when it cannot be saved', (tester) async {
      setUpOneOfEach();
      todos.failing = true;
      await open(tester);
      await tap(tester, inRow('Buy milk', find.byType(Checkbox)));
      expect(find.text('That could not be saved. Try again.'), findsOneWidget);
      expect(row('Buy milk'), findsOneWidget);
    });
  });

  for (final (title, page) in [
    ('Buy milk', 'Edit to-do'),
    ('Water daily', 'Edit strategy'),
    ('Order the wood', 'Edit subtask'),
    ('Do the laundry', 'Edit routine'),
  ]) {
    group('"$page"', () {
      testWidgets('opens and can take it off', (tester) async {
        setUpOneOfEach();
        await open(tester);
        await tap(tester, find.text(title));
        expect(find.text(page), findsOneWidget);
        await tap(tester, find.byTooltip('Take off the shortlist'));
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(row(title), findsNothing);
        expect(find.byType(ListTile), findsNWidgets(3));
      });

      testWidgets('archives, with undo', (tester) async {
        setUpOneOfEach();
        await open(tester);
        await tap(tester, find.text(title));
        await tap(tester, find.byTooltip('Archive'));
        expect(row(title), findsNothing);
        await tap(tester, find.text('Undo'));
        expect(row(title), findsOneWidget);
      });
    });
  }

  testWidgets('ticking a strategy closes it, with undo', (tester) async {
    setUpOneOfEach();
    final before = strategies['Water daily']!;
    await open(tester);
    await tap(tester, inRow('Water daily', find.byType(Checkbox)));
    expect(row('Water daily'), findsNothing);
    expect(find.text('Closed: Water daily'), findsOneWidget);
    final closed = strategies['Water daily']!;
    expect(closed.status, StrategyStatus.closed);
    expect(closed.archived, isTrue);
    expect(
      (closed.title, closed.outcome, closed.notes),
      (before.title, before.outcome, before.notes),
    );
    expect(
      (closed.priority, closed.checkInDate),
      (before.priority, before.checkInDate),
    );
    await tap(tester, find.text('Undo'));
    expect(row('Water daily'), findsOneWidget);
    expect(strategies['Water daily']!.status, before.status);
    expect(strategies.putBacks.single, (id: 'Water daily', undo: true));
  });

  testWidgets('a strategy that cannot be closed stays', (tester) async {
    setUpOneOfEach();
    strategies.failing = true;
    await open(tester);
    await tap(tester, inRow('Water daily', find.byType(Checkbox)));
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    expect(row('Water daily'), findsOneWidget);
  });

  testWidgets('closing a strategy on its page takes it off, with undo', (
    tester,
  ) async {
    setUpOneOfEach();
    await open(tester);
    await tap(tester, find.text('Water daily'));
    await tap(tester, find.text('Closed'));
    await tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(row('Water daily'), findsNothing);
    await tap(tester, find.text('Undo'));
    expect(row('Water daily'), findsOneWidget);
    expect(strategies['Water daily']!.status, StrategyStatus.trying);
  });

  testWidgets('says how to add something when it is empty', (tester) async {
    await open(tester);
    expect(find.text('Your shortlist is empty'), findsOneWidget);
    expect(find.textContaining('tap the star'), findsOneWidget);
  });

  testWidgets('shows progress, then what went wrong', (tester) async {
    final broken = BrokenShortlistDataAccess();
    shortlist = broken;
    await open(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    broken.list.addError(StateError('storage unavailable'));
    await tester.pump();
    expect(find.text('Your shortlist could not be loaded'), findsOneWidget);
    expect(find.textContaining('storage unavailable'), findsOneWidget);
  });

  testWidgets('long titles leave room for the rest on a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final long = 'long title ' * 1000;
    setUpItems(
      subtask: [subtask(long, due: Day(2026, 12, 25))],
      parents: {long: 'project ' * 1000},
    );
    shortlist.put(ShortlistType.subtask, long);
    await open(tester);
    expect(tester.getSize(find.byType(ListTile)).height, lessThan(150));
    expect(find.text('due today').hitTestable(), findsOneWidget);
    expect(find.byType(DecayCircle).hitTestable(), findsOneWidget);
  });
}
