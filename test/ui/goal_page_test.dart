import 'dart:async';

import 'package:collector/domain/day.dart';
import 'package:collector/domain/goal.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/strategy.dart';
import 'package:collector/domain/strategy_data_access.dart';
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
class BrokenStrategyDataAccess extends FakeStrategyDataAccess {
  final strategies = StreamController<GoalStrategies>();

  @override
  Stream<GoalStrategies> watchGoal(String goalId) => strategies.stream;
}

Goal goal(String title) => Goal(
  id: title,
  title: title,
  snooze: false,
  pinned: false,
  archived: false,
  createdAt: DateTime.utc(2026, 12),
  lastEditedAt: DateTime.utc(2026, 12),
  openStrategies: 0,
  archivedStrategies: 0,
  nextCheckIn: null,
  linkedProjects: 0,
);

Strategy strategy(
  String title, {
  String goal = 'Get a job',
  StrategyStatus status = StrategyStatus.notTried,
  StrategyOutcome? outcome,
  Priority priority = Priority.none,
  Day? checkInDate,
  int hour = 0,
}) => Strategy(
  id: title,
  goalId: goal,
  title: title,
  status: status,
  outcome: outcome,
  notes: null,
  priority: priority,
  checkInDate: checkInDate,
  archived: status == StrategyStatus.closed,
  createdAt: DateTime.utc(2026, 12, 1, hour),
  lastEditedAt: DateTime.utc(2026, 12, 1, hour),
);

void main() {
  /// Opens the Goals page, then the goal called [title].
  Future<void> open(
    WidgetTester tester,
    FakeStrategyDataAccess strategies, {
    String title = 'Get a job',
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GoalsPage(
          notes: FakeNoteDataAccess(),
          shortlist: FakeShortlistDataAccess(),
          settings: FakeSettingsDataAccess(),
          goals: FakeGoalDataAccess([goal('Get a job'), goal('Read more')]),
          strategies: strategies,
          projects: FakeProjectDataAccess(),
          subtasks: FakeSubtaskDataAccess(),
          today: () => Day(2026, 12, 25),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text(title));
    // Not pumpAndSettle, which never ends while a progress circle turns.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text(title)),
      findsOneWidget,
    );
  }

  final box = find.byType(TextField);
  final addButton = find.widgetWithIcon(IconButton, Icons.add);

  Finder row(String title) => find.widgetWithText(ListTile, title);
  Finder inRow(String title, Finder finder) =>
      find.descendant(of: row(title), matching: finder);

  testWidgets('shows progress, then says so if it cannot be loaded', (
    tester,
  ) async {
    final strategies = BrokenStrategyDataAccess();
    await open(tester, strategies);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    strategies.strategies.addError(StateError('disk is broken'));
    await tester.pump();
    expect(
      find.text('The strategies, projects and notes could not be loaded'),
      findsOneWidget,
    );
    expect(find.textContaining('disk is broken'), findsOneWidget);
  });

  testWidgets('says so when there are no open strategies', (tester) async {
    await open(
      tester,
      FakeStrategyDataAccess([
        strategy('other', goal: 'Read more'),
        strategy('closed', status: StrategyStatus.closed),
      ]),
    );
    expect(find.text('No open strategies'), findsOneWidget);
    expect(row('other'), findsNothing);
  });

  testWidgets('puts trying first, then more flags, then newest', (
    tester,
  ) async {
    await open(
      tester,
      FakeStrategyDataAccess([
        strategy('old', hour: 1),
        strategy('new', hour: 2),
        strategy('flagged', priority: Priority.twoFlags),
        strategy('trying', status: StrategyStatus.trying),
      ]),
    );
    final tops = [
      for (final title in ['trying', 'flagged', 'new', 'old'])
        tester.getTopLeft(find.text(title)).dy,
    ];
    expect(tops, [...tops]..sort());
  });

  testWidgets('shows status, outcome, flags and check-in date', (tester) async {
    await open(
      tester,
      FakeStrategyDataAccess([
        strategy('plain'),
        strategy(
          'full',
          status: StrategyStatus.trying,
          outcome: StrategyOutcome.didNotWork,
          priority: Priority.twoFlags,
          checkInDate: Day(2026, 12, 28),
        ),
      ]),
    );
    expect(inRow('plain', find.text('Not tried')), findsOneWidget);
    expect(inRow('plain', find.byIcon(Icons.flag)), findsNothing);
    expect(
      inRow('full', find.text("Trying · Didn't work · Check-in: Mon, Dec 28")),
      findsOneWidget,
    );
    expect(inRow('full', find.byIcon(Icons.flag)), findsNWidgets(2));
  });

  testWidgets('highlights only check-ins that are due, not in red', (
    tester,
  ) async {
    await open(
      tester,
      FakeStrategyDataAccess([
        strategy('past', checkInDate: Day(2026, 12, 24)),
        strategy('today', checkInDate: Day(2026, 12, 25)),
        strategy('later', checkInDate: Day(2026, 12, 26)),
      ]),
    );
    Color? color(String date) {
      Color? found;
      final text = tester.widget<Text>(find.textContaining('Check-in: $date'));
      text.textSpan!.visitChildren((span) {
        if (span is TextSpan && span.text == 'Check-in: $date') {
          found = span.style?.color;
        }
        return true;
      });
      return found;
    }

    final colors = Theme.of(tester.element(find.text('past'))).colorScheme;
    expect(color('Thu, Dec 24'), colors.primary);
    expect(color('Today'), colors.primary);
    expect(color('Tomorrow'), isNull);
    expect(colors.primary, isNot(colors.error));
  });

  testWidgets('cuts a very long title to two lines', (tester) async {
    final long = 'long title ' * 1000;
    await open(
      tester,
      FakeStrategyDataAccess([strategy(long), strategy('short')]),
    );
    expect(tester.takeException(), isNull);
    final oneLine = tester.getSize(find.text('short')).height;
    expect(tester.getSize(find.text(long)).height, oneLine * 2);
  });

  testWidgets('adding saves to this goal and keeps the keyboard', (
    tester,
  ) async {
    final strategies = FakeStrategyDataAccess();
    await open(tester, strategies);
    expect(tester.testTextInput.isVisible, isFalse);
    await tester.enterText(box, ' Ask\nfriends ');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(row('Ask friends'), findsOneWidget);
    expect(strategies.all.single.goalId, 'Get a job');
    expect(tester.widget<TextField>(box).controller!.text, isEmpty);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('adding does nothing without a title', (tester) async {
    final strategies = FakeStrategyDataAccess();
    await open(tester, strategies);
    await tester.enterText(box, '  ');
    await tester.pump();
    expect(tester.widget<IconButton>(addButton).onPressed, isNull);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(strategies.all, isEmpty);
  });

  testWidgets('a failed add keeps the text and says so', (tester) async {
    final strategies = FakeStrategyDataAccess()..failing = true;
    await open(tester, strategies);
    await tester.enterText(box, 'Ask friends');
    await tester.pump();
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(box).controller!.text, 'Ask friends');
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);
  });

  testWidgets('going back shows the goals, with the keyboard closed', (
    tester,
  ) async {
    await open(tester, FakeStrategyDataAccess());
    await tester.tap(box);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(row('Read more'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
