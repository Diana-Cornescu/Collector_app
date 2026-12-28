import 'package:collector/domain/day.dart';
import 'package:collector/domain/goal.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/strategy.dart';
import 'package:collector/ui/goal_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_goal_data_access.dart';
import 'fake_note_data_access.dart';
import 'fake_project_data_access.dart';
import 'fake_shortlist_data_access.dart';
import 'fake_strategy_data_access.dart';
import 'fake_subtask_data_access.dart';

void main() {
  final goal = Goal(
    id: 'goal',
    title: 'Get a job',
    snooze: false,
    pinned: false,
    archived: false,
    createdAt: DateTime.utc(2026, 12),
    lastEditedAt: DateTime.utc(2026, 12),
    openStrategies: 1,
    archivedStrategies: 0,
    nextCheckIn: null,
    linkedProjects: 0,
  );

  Strategy strategy({
    StrategyStatus status = StrategyStatus.trying,
    StrategyOutcome? outcome = StrategyOutcome.mixed,
    String? notes = 'Two replies.\nCall instead.',
    Priority priority = Priority.oneFlag,
    Day? checkInDate,
  }) => Strategy(
    id: 'a',
    goalId: 'goal',
    title: 'Ask friends',
    status: status,
    outcome: outcome,
    notes: notes,
    priority: priority,
    checkInDate: checkInDate ?? Day(2026, 12, 28),
    archived: false,
    createdAt: DateTime.utc(2026, 12),
    lastEditedAt: DateTime.utc(2026, 12),
  );

  final editPage = find.text('Edit strategy');
  final titleBox = find.widgetWithText(TextField, 'Title');
  final notesBox = find.widgetWithText(TextField, 'Notes');
  final save = find.widgetWithText(FilledButton, 'Save');
  Finder chip(String label) => find.widgetWithText(ChoiceChip, label);

  late FakeStrategyDataAccess strategies;

  /// Opens the goal's page, then its only strategy.
  Future<void> open(WidgetTester tester, Strategy original) async {
    // Tall enough to show every field at once.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    strategies = FakeStrategyDataAccess([original]);
    await tester.pumpWidget(
      MaterialApp(
        home: GoalPage(
          notes: FakeNoteDataAccess(),
          shortlist: FakeShortlistDataAccess(),
          goal: goal,
          goals: FakeGoalDataAccess([goal]),
          strategies: strategies,
          projects: FakeProjectDataAccess(),
          subtasks: FakeSubtaskDataAccess(),
          today: () => Day(2026, 12, 25),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ask friends'));
    await tester.pumpAndSettle();
    expect(editPage, findsOneWidget);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, Finder box, String text) async {
    await tester.enterText(box, text);
    await tester.pump();
  }

  bool chosen(WidgetTester tester, String label) =>
      tester.widget<ChoiceChip>(chip(label)).selected;
  bool canSave(WidgetTester tester) =>
      tester.widget<FilledButton>(save).onPressed != null;

  testWidgets('shows the strategy as it is, with the keyboard closed', (
    tester,
  ) async {
    await open(tester, strategy());
    String text(Finder box) => tester.widget<TextField>(box).controller!.text;
    expect(text(titleBox), 'Ask friends');
    expect(text(notesBox), 'Two replies.\nCall instead.');
    for (final (label, expected) in [
      ('Not tried', false),
      ('Trying', true),
      ('Closed', false),
      ('Worked', false),
      ("Didn't work", false),
      ('Mixed', true),
    ]) {
      expect(chosen(tester, label), expected, reason: label);
    }
    expect(find.byTooltip('One flag'), findsOneWidget);
    expect(find.text('Mon, Dec 28'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(canSave(tester), isFalse);
  });

  testWidgets('saves every field and returns to the goal', (tester) async {
    await open(tester, strategy());
    await type(tester, titleBox, ' Ask\nmore friends ');
    await type(tester, notesBox, ' First line.\nSecond line. ');
    await tap(tester, chip('Not tried'));
    await tap(tester, chip('Worked'));
    await tap(tester, find.byTooltip('One flag'));
    await tap(tester, find.byTooltip('Check-in date'));
    await tester.tap(find.text('30'));
    await tap(tester, find.text('OK'));
    await tap(tester, save);

    expect(editPage, findsNothing);
    final saved = strategies['a']!;
    expect(saved.title, 'Ask more friends');
    expect(saved.notes, 'First line.\nSecond line.');
    expect(saved.status, StrategyStatus.notTried);
    expect(saved.outcome, StrategyOutcome.worked);
    expect(saved.priority, Priority.twoFlags);
    expect(saved.checkInDate, Day(2026, 12, 30));
    expect(saved.archived, isFalse);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('outcome, notes and check-in date can be cleared', (
    tester,
  ) async {
    await open(tester, strategy());
    await tap(tester, chip('Mixed'));
    expect(chosen(tester, 'Mixed'), isFalse);
    await type(tester, notesBox, '  ');
    await tap(tester, find.byTooltip('Remove check-in date'));
    await tap(tester, save);
    final saved = strategies['a']!;
    expect((saved.outcome, saved.notes, saved.checkInDate), (null, null, null));
  });

  testWidgets('the message after closing uses the new title', (tester) async {
    await open(tester, strategy());
    await type(tester, titleBox, 'Call friends');
    await tap(tester, chip('Closed'));
    await tap(tester, save);
    expect(find.text('Closed: Call friends'), findsOneWidget);
  });

  testWidgets('a status is always chosen', (tester) async {
    await open(tester, strategy());
    await tap(tester, chip('Trying'));
    expect(chosen(tester, 'Trying'), isTrue);
    expect(canSave(tester), isFalse);
  });

  for (final status in [StrategyStatus.notTried, StrategyStatus.trying]) {
    testWidgets('outcome and notes can be added while ${status.name}', (
      tester,
    ) async {
      await open(tester, strategy(status: status, outcome: null, notes: null));
      await tap(tester, chip("Didn't work"));
      await type(tester, notesBox, 'Why');
      await tap(tester, save);
      final saved = strategies['a']!;
      expect(
        (saved.status, saved.outcome, saved.notes),
        (status, StrategyOutcome.didNotWork, 'Why'),
      );
    });

    testWidgets('closing from ${status.name} archives, and undo restores it', (
      tester,
    ) async {
      await open(tester, strategy(status: status));
      await type(tester, notesBox, 'Finished');
      await tap(tester, chip('Closed'));
      await tap(tester, save);
      expect(editPage, findsNothing);
      expect(find.widgetWithText(ListTile, 'Ask friends'), findsNothing);
      final closed = strategies['a']!;
      expect((closed.status, closed.archived), (StrategyStatus.closed, true));
      expect(find.text('Closed: Ask friends'), findsOneWidget);

      await tap(tester, find.text('Undo'));
      expect(find.widgetWithText(ListTile, 'Ask friends'), findsOneWidget);
      final back = strategies['a']!;
      expect((back.status, back.archived), (status, false));
      expect(back.notes, 'Finished', reason: 'only the closing is undone');
      expect(strategies.putBacks, [(id: 'a', undo: true)]);
    });
  }

  testWidgets('can save only when something changed and there is a title', (
    tester,
  ) async {
    await open(tester, strategy());
    for (final (box, text, expected) in [
      (titleBox, 'Ask more', true),
      (titleBox, ' ', false),
      (titleBox, 'Ask friends ', false),
      (notesBox, 'New', true),
      (notesBox, 'Two replies.\nCall instead.\n', false),
    ]) {
      await type(tester, box, text);
      expect(canSave(tester), expected, reason: '"$text"');
    }
    await type(tester, titleBox, '');
    expect(find.text('A strategy needs a title'), findsOneWidget);
  });

  testWidgets('a failed save keeps the changes and says so', (tester) async {
    final original = strategy();
    await open(tester, original);
    await type(tester, notesBox, 'New');
    await tap(tester, chip('Closed'));
    strategies.failing = true;
    await tap(tester, save);
    expect(editPage, findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(chosen(tester, 'Closed'), isTrue);
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    expect(strategies['a'], original);
  });

  testWidgets('leaving asks first only when something changed', (tester) async {
    final original = strategy();
    await open(tester, original);
    await tap(tester, find.byType(BackButton));
    expect(editPage, findsNothing);

    await tap(tester, find.text('Ask friends'));
    await type(tester, notesBox, 'New');
    await tap(tester, find.byType(BackButton));
    expect(find.text('Discard your changes?'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(find.text('New'), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    await tap(tester, find.text('Discard'));
    expect(editPage, findsNothing);
    expect(strategies['a'], original);
  });

  testWidgets('archiving keeps the status and can be undone', (tester) async {
    await open(tester, strategy());
    await tap(tester, find.byTooltip('Archive'));
    expect(editPage, findsNothing);
    var now = strategies['a']!;
    expect((now.status, now.archived), (StrategyStatus.trying, true));
    await tap(tester, find.text('Undo'));
    now = strategies['a']!;
    expect((now.status, now.archived), (StrategyStatus.trying, false));
    expect(strategies.putBacks, [(id: 'a', undo: true)]);
  });

  testWidgets('deleting happens only after confirming', (tester) async {
    await open(tester, strategy());
    await tap(tester, find.byTooltip('Delete'));
    expect(find.text('Delete this strategy?'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(strategies['a'], isNotNull);
    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(strategies['a'], isNull);
    expect(editPage, findsNothing);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('very long notes fit', (tester) async {
    await open(tester, strategy(notes: 'long notes\n' * 500));
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      save,
      1000,
      scrollable: find.byType(Scrollable).first,
    );
    expect(save.hitTestable(), findsOneWidget);
  });
}
