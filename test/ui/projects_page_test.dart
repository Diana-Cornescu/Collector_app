import 'dart:async';

import 'package:collector/domain/day.dart';
import 'package:collector/domain/project.dart';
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
class BrokenProjectDataAccess extends FakeProjectDataAccess {
  final open = StreamController<List<Project>>();

  @override
  Stream<List<Project>> watchOpen() => open.stream;
}

Project project(
  String title, {
  bool snooze = false,
  Day? endDate,
  int subtasks = 0,
  int archivedSubtasks = 0,
  Day? nextDueDate,
}) => Project(
  id: title,
  title: title,
  goal: null,
  endDate: endDate,
  snooze: snooze,
  pinned: false,
  archived: false,
  createdAt: DateTime.utc(2026, 12),
  lastEditedAt: DateTime.utc(2026, 12),
  openSubtasks: subtasks,
  archivedSubtasks: archivedSubtasks,
  nextDueDate: nextDueDate,
);

void main() {
  var today = Day(2026, 12, 25);
  setUp(() => today = Day(2026, 12, 25));

  Future<void> open(WidgetTester tester, FakeProjectDataAccess projects) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ProjectsPage(
          notes: FakeNoteDataAccess(),
          shortlist: FakeShortlistDataAccess(),
          settings: FakeSettingsDataAccess(),
          projects: projects,
          subtasks: FakeSubtaskDataAccess(),
          goals: FakeGoalDataAccess(),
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

  /// Acts out leaving the app and coming back to it.
  Future<void> comeBack(WidgetTester tester) async {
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
  }

  group('the list', () {
    testWidgets('shows progress, then says so if it cannot be loaded', (
      tester,
    ) async {
      final projects = BrokenProjectDataAccess();
      await open(tester, projects);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      projects.open.addError(StateError('disk is broken'));
      await tester.pump();
      expect(find.text('Your projects could not be loaded'), findsOneWidget);
      expect(find.textContaining('disk is broken'), findsOneWidget);
    });

    testWidgets('says so when there are no projects', (tester) async {
      await open(tester, FakeProjectDataAccess());
      expect(find.text('You have no projects yet'), findsOneWidget);
      expect(find.text('Snoozed'), findsNothing);
    });

    testWidgets('is alphabetical, with snoozed projects below', (tester) async {
      await open(
        tester,
        FakeProjectDataAccess([
          project('Zoo', snooze: true),
          project('Banjo'),
          project('apple', snooze: true),
          project('art'),
        ]),
      );
      final tops = [
        for (final text in ['art', 'Banjo', 'Snoozed', 'apple', 'Zoo'])
          top(tester, text),
      ];
      expect(tops, [...tops]..sort());
    });

    testWidgets('has a "Snoozed" heading only when needed', (tester) async {
      final projects = FakeProjectDataAccess([project('a')]);
      await open(tester, projects);
      expect(find.text('Snoozed'), findsNothing);
      await projects.edit(
        'a',
        title: 'a',
        goalId: null,
        endDate: null,
        snooze: true,
      );
      await tester.pump();
      expect(find.text('Snoozed'), findsOneWidget);
      expect(row('a'), findsOneWidget);
    });

    testWidgets('counts open subtasks', (tester) async {
      await open(
        tester,
        FakeProjectDataAccess([
          project('a', archivedSubtasks: 4),
          project('b', subtasks: 1),
          project('c', subtasks: 12),
        ]),
      );
      expect(inRow('a', 'No open subtasks'), findsOneWidget);
      expect(inRow('b', '1 subtask'), findsOneWidget);
      expect(inRow('c', '12 subtasks'), findsOneWidget);
    });

    testWidgets('shows the end date, in red once it has passed', (
      tester,
    ) async {
      await open(
        tester,
        FakeProjectDataAccess([
          project('late', endDate: Day(2026, 12, 24)),
          project('today', endDate: Day(2026, 12, 25)),
          project('on hold', endDate: Day(2026, 12, 24), snooze: true),
        ]),
      );
      Color? color(String title) {
        final text = tester.widget<RichText>(
          find.descendant(
            of: row(title),
            matching: find.textContaining('End date', findRichText: true),
          ),
        );
        Color? found;
        text.text.visitChildren((span) {
          if (span is TextSpan && (span.text ?? '').startsWith('End date')) {
            found = span.style?.color;
          }
          return true;
        });
        return found;
      }

      final red = Theme.of(tester.element(row('late'))).colorScheme.error;
      expect(
        find.textContaining('End date: Today', findRichText: true),
        findsOneWidget,
      );
      expect(color('late'), red);
      expect(color('today'), isNot(red));
      expect(color('on hold'), isNot(red));

      today = Day(2026, 12, 26);
      await comeBack(tester);
      expect(color('today'), red);
    });

    testWidgets('points out an overdue subtask, unless snoozed', (
      tester,
    ) async {
      await open(
        tester,
        FakeProjectDataAccess([
          project('late', subtasks: 1, nextDueDate: Day(2026, 12, 24)),
          project('today', subtasks: 1, nextDueDate: Day(2026, 12, 25)),
          project(
            'on hold',
            subtasks: 1,
            nextDueDate: Day(2026, 12, 24),
            snooze: true,
          ),
        ]),
      );
      expect(inRow('late', 'Subtask overdue'), findsOneWidget);
      expect(find.text('Subtask overdue'), findsOneWidget);

      today = Day(2026, 12, 26);
      await comeBack(tester);
      expect(inRow('today', 'Subtask overdue'), findsOneWidget);
      expect(find.text('Subtask overdue'), findsNWidgets(2));
    });

    testWidgets('cuts a very long title to two lines', (tester) async {
      final long = 'long title ' * 1000;
      await open(
        tester,
        FakeProjectDataAccess([project(long), project('short')]),
      );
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
        final projects = FakeProjectDataAccess();
        await open(tester, projects);
        expect(tester.testTextInput.isVisible, isFalse);
        await tester.tap(box);
        await tester.enterText(box, ' Paint the\nwall ');
        await tester.pump();
        await add(tester);
        await tester.pumpAndSettle();
        expect(row('Paint the wall'), findsOneWidget);
        expect(typed(tester), isEmpty);
        expect(tester.testTextInput.isVisible, isTrue);
      });
    }

    testWidgets('does nothing without a title', (tester) async {
      final projects = FakeProjectDataAccess();
      await open(tester, projects);
      await tester.enterText(box, '  ');
      await tester.pump();
      expect(tester.widget<IconButton>(addButton).onPressed, isNull);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(projects.all, isEmpty);
    });

    testWidgets('twice quickly saves once', (tester) async {
      final projects = FakeProjectDataAccess()..addWaitsFor = Completer();
      await open(tester, projects);
      await tester.enterText(box, 'Paint the wall');
      await tester.pump();
      await tester.tap(addButton);
      await tester.tap(addButton);
      projects.addWaitsFor!.complete();
      await tester.pumpAndSettle();
      expect(projects.all, hasLength(1));
    });

    testWidgets('keeps the text and says so when it fails', (tester) async {
      final projects = FakeProjectDataAccess()..failing = true;
      await open(tester, projects);
      await tester.enterText(box, 'Paint the wall');
      await tester.pump();
      await tester.tap(addButton);
      await tester.pumpAndSettle();
      expect(typed(tester), 'Paint the wall');
      expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    });
  });
}
