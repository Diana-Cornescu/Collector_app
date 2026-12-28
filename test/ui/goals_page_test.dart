import 'dart:async';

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

/// A list that never arrives, or fails to.
class BrokenGoalDataAccess extends FakeGoalDataAccess {
  final open = StreamController<List<Goal>>();

  @override
  Stream<List<Goal>> watchOpen() => open.stream;
}

Goal goal(
  String title, {
  bool snooze = false,
  int strategies = 0,
  int archivedStrategies = 0,
  Day? nextCheckIn,
}) => Goal(
  id: title,
  title: title,
  snooze: snooze,
  pinned: false,
  archived: false,
  createdAt: DateTime.utc(2026, 12),
  lastEditedAt: DateTime.utc(2026, 12),
  openStrategies: strategies,
  archivedStrategies: archivedStrategies,
  nextCheckIn: nextCheckIn,
  linkedProjects: 0,
);

void main() {
  var today = Day(2026, 12, 25);
  setUp(() => today = Day(2026, 12, 25));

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
          today: () => today,
        ),
      ),
    );
    await tester.pump();
  }

  final box = find.byType(TextField);
  final addButton = find.widgetWithIcon(IconButton, Icons.add);

  Finder row(String title) => find.widgetWithText(ListTile, title);
  Finder inRow(String title, String text) =>
      find.descendant(of: row(title), matching: find.text(text));
  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;
  String typed(WidgetTester tester) =>
      tester.widget<TextField>(box).controller!.text;

  group('the list', () {
    testWidgets('shows progress, then says so if it cannot be loaded', (
      tester,
    ) async {
      final goals = BrokenGoalDataAccess();
      await open(tester, goals);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      goals.open.addError(StateError('disk is broken'));
      await tester.pump();
      expect(find.text('Your goals could not be loaded'), findsOneWidget);
      expect(find.textContaining('disk is broken'), findsOneWidget);
    });

    testWidgets('says so when there are no goals', (tester) async {
      await open(tester, FakeGoalDataAccess());
      expect(find.text('You have no goals yet'), findsOneWidget);
      expect(find.text('Snoozed'), findsNothing);
    });

    testWidgets('is alphabetical, with snoozed goals below', (tester) async {
      await open(
        tester,
        FakeGoalDataAccess([
          goal('Zoo', snooze: true),
          goal('Banjo'),
          goal('apple', snooze: true),
          goal('art'),
        ]),
      );
      final tops = [
        for (final text in ['art', 'Banjo', 'Snoozed', 'apple', 'Zoo'])
          top(tester, text),
      ];
      expect(tops, [...tops]..sort());
    });

    testWidgets('has a "Snoozed" heading only when needed', (tester) async {
      final goals = FakeGoalDataAccess([goal('a')]);
      await open(tester, goals);
      expect(find.text('Snoozed'), findsNothing);
      await goals.edit('a', title: 'a', snooze: true);
      await tester.pump();
      expect(find.text('Snoozed'), findsOneWidget);
      expect(row('a'), findsOneWidget);
    });

    testWidgets('counts open strategies', (tester) async {
      await open(
        tester,
        FakeGoalDataAccess([
          goal('a', archivedStrategies: 4),
          goal('b', strategies: 1),
          goal('c', strategies: 12),
        ]),
      );
      expect(inRow('a', 'No open strategies'), findsOneWidget);
      expect(inRow('b', '1 strategy'), findsOneWidget);
      expect(inRow('c', '12 strategies'), findsOneWidget);
    });

    testWidgets('points out a check-in from its day on, unless snoozed', (
      tester,
    ) async {
      await open(
        tester,
        FakeGoalDataAccess([
          goal('today', strategies: 1, nextCheckIn: Day(2026, 12, 25)),
          goal('tomorrow', strategies: 1, nextCheckIn: Day(2026, 12, 26)),
          goal(
            'snoozed',
            strategies: 1,
            nextCheckIn: Day(2026, 12, 25),
            snooze: true,
          ),
        ]),
      );
      expect(inRow('today', 'Check-in due'), findsOneWidget);
      expect(find.text('Check-in due'), findsOneWidget);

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
      expect(inRow('tomorrow', 'Check-in due'), findsOneWidget);
    });

    testWidgets('cuts a very long title to two lines', (tester) async {
      final long = 'long title ' * 1000;
      await open(tester, FakeGoalDataAccess([goal(long), goal('short')]));
      expect(tester.takeException(), isNull);
      final oneLine = tester.getSize(find.text('short')).height;
      expect(tester.getSize(find.text(long)).height, oneLine * 2);
    });
  });

  group('adding', () {
    for (final (name, add) in [
      (
        'with Enter',
        (WidgetTester t) => t.testTextInput.receiveAction(TextInputAction.done),
      ),
      ('with the button', (WidgetTester t) => t.tap(addButton)),
    ]) {
      testWidgets('$name saves, clears the box and keeps the keyboard', (
        tester,
      ) async {
        final goals = FakeGoalDataAccess();
        await open(tester, goals);
        expect(tester.testTextInput.isVisible, isFalse);
        await tester.tap(box);
        await tester.enterText(box, ' Get a\njob ');
        await tester.pump();
        await add(tester);
        await tester.pumpAndSettle();
        expect(row('Get a job'), findsOneWidget);
        expect(typed(tester), isEmpty);
        expect(tester.testTextInput.isVisible, isTrue);
      });
    }

    testWidgets('does nothing without a title', (tester) async {
      final goals = FakeGoalDataAccess();
      await open(tester, goals);
      await tester.enterText(box, '  ');
      await tester.pump();
      expect(tester.widget<IconButton>(addButton).onPressed, isNull);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(goals.all, isEmpty);
    });

    testWidgets('twice quickly saves once', (tester) async {
      final goals = FakeGoalDataAccess()..addWaitsFor = Completer();
      await open(tester, goals);
      await tester.enterText(box, 'Get a job');
      await tester.pump();
      await tester.tap(addButton);
      await tester.tap(addButton);
      goals.addWaitsFor!.complete();
      await tester.pumpAndSettle();
      expect(goals.all, hasLength(1));
    });

    testWidgets('keeps the text and says so when it fails', (tester) async {
      final goals = FakeGoalDataAccess()..failing = true;
      await open(tester, goals);
      await tester.enterText(box, 'Get a job');
      await tester.pump();
      await tester.tap(addButton);
      await tester.pumpAndSettle();
      expect(typed(tester), 'Get a job');
      expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    });
  });
}
