import 'package:collector/domain/day.dart';
import 'package:collector/domain/note.dart';
import 'package:collector/domain/note_data_access.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/strategy.dart';
import 'package:collector/domain/subtask.dart';
import 'package:collector/ui/goals_page.dart';
import 'package:collector/ui/projects_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'examples.dart';
import 'fake_goal_data_access.dart';
import 'fake_note_data_access.dart';
import 'fake_project_data_access.dart';
import 'fake_settings_data_access.dart';
import 'fake_shortlist_data_access.dart';
import 'fake_strategy_data_access.dart';
import 'fake_subtask_data_access.dart';

/// Notes that fail to load.
class BrokenNoteDataAccess extends FakeNoteDataAccess {
  @override
  Stream<NoteList> watchGoal(String goalId) =>
      Stream.error(StateError('disk is broken'));

  @override
  Stream<NoteList> watchProject(String projectId) => watchGoal(projectId);
}

/// Changed at noon on [day] of December 2026.
DateTime noon(int day) => DateTime(2026, 12, day, 12).toUtc();

void main() {
  final goal = exampleGoal('g', title: 'Grow vegetables');
  final project = exampleProject('p', title: 'Build a garden bed');

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  final save = find.widgetWithText(FilledButton, 'Save');

  // Works the same on both pages, so every test is run on each.
  for (final type in LinkType.values) {
    final ofGoal = type == LinkType.goal;
    final title = ofGoal ? goal.title : project.title;
    final here = ofGoal ? placeOfGoal(goal) : placeOfProject(project);
    final elsewhere = ofGoal ? placeOfProject(project) : placeOfGoal(goal);
    final child = ofGoal ? 'strategy' : 'subtask';

    group('on the page of a ${type.name}', () {
      late FakeGoalDataAccess goals;
      late FakeProjectDataAccess projects;

      setUp(() {
        goals = FakeGoalDataAccess([goal]);
        projects = FakeProjectDataAccess([project]);
      });

      /// Opens the page, with an open and an archived strategy or subtask.
      Future<void> open(WidgetTester tester, FakeNoteDataAccess notes) async {
        final subtasks = FakeSubtaskDataAccess([
          for (final archived in [false, true])
            Subtask(
              id: '$archived',
              projectId: 'p',
              title: archived ? 'archived $child' : 'open $child',
              done: false,
              dueDate: null,
              priority: Priority.none,
              archived: archived,
              createdAt: noon(5),
              lastEditedAt: noon(5),
            ),
        ]);
        await tester.pumpWidget(
          MaterialApp(
            home: ofGoal
                ? GoalsPage(
                    goals: goals,
                    strategies: FakeStrategyDataAccess([
                      for (final archived in [false, true])
                        Strategy(
                          id: '$archived',
                          goalId: 'g',
                          title: archived ? 'archived $child' : 'open $child',
                          status: StrategyStatus.trying,
                          outcome: null,
                          notes: null,
                          priority: Priority.none,
                          checkInDate: null,
                          archived: archived,
                          createdAt: noon(5),
                          lastEditedAt: noon(5),
                        ),
                    ]),
                    projects: projects,
                    subtasks: subtasks,
                    notes: notes,
                    shortlist: FakeShortlistDataAccess(),
                    settings: FakeSettingsDataAccess(),
                    today: () => Day(2026, 12, 25),
                  )
                : ProjectsPage(
                    projects: projects,
                    subtasks: subtasks,
                    goals: goals,
                    notes: notes,
                    shortlist: FakeShortlistDataAccess(),
                    settings: FakeSettingsDataAccess(),
                    today: () => Day(2026, 12, 25),
                  ),
          ),
        );
        await tester.pumpAndSettle();
        await tap(tester, find.text(title));
      }

      FakeNoteDataAccess withNotes(List<Note> notes) =>
          FakeNoteDataAccess(notes, goals, projects);

      testWidgets('open notes are below the open ${child}s', (tester) async {
        await open(
          tester,
          withNotes([
            exampleNote('older', place: here, day: 3),
            exampleNote('newer', place: here, day: 4),
            exampleNote('elsewhere', place: elsewhere),
            exampleNote('miscellaneous'),
          ]),
        );
        final order = [
          'open $child',
          'Notes',
          'newer',
          'older',
          'Archived',
        ].map((text) => top(tester, text)).toList();
        expect(order, [...order]..sort());
        expect(find.text('elsewhere'), findsNothing);
        expect(find.text('miscellaneous'), findsNothing);
        expect(find.byIcon(Icons.sticky_note_2_outlined), findsNothing);
      });

      testWidgets('the heading shows only with open notes', (tester) async {
        final notes = withNotes([
          exampleNote('old', place: here, archived: true),
        ]);
        await open(tester, notes);
        expect(find.text('Notes'), findsNothing);
        await notes.putBack('old');
        await tester.pumpAndSettle();
        expect(find.text('Notes'), findsOneWidget);
        expect(find.text('old'), findsOneWidget);
      });

      testWidgets('archived notes are among the others, latest first', (
        tester,
      ) async {
        await open(
          tester,
          withNotes([
            exampleNote('early', place: here, archived: true, day: 4),
            exampleNote('late', place: here, archived: true, day: 6),
          ]),
        );
        expect(find.text('late'), findsNothing);
        await tap(tester, find.text('Archived'));
        expect(top(tester, 'late'), lessThan(top(tester, 'archived $child')));
        expect(top(tester, 'archived $child'), lessThan(top(tester, 'early')));
        expect(find.byIcon(Icons.sticky_note_2_outlined), findsNWidgets(2));
        await tap(tester, find.text('early'));
        await tap(tester, find.byTooltip('Put back'));
        expect(top(tester, 'early'), lessThan(top(tester, 'Archived')));
      });

      testWidgets('a new note is linked to it', (tester) async {
        final notes = withNotes([]);
        await open(tester, notes);
        await tap(tester, find.byTooltip('Add note'));
        final kind = ofGoal ? 'Goal' : 'Project';
        expect(find.text('$kind: $title'), findsOneWidget);
        await tester.enterText(find.byType(TextField).last, 'Near the tap');
        await tester.pump();
        await tap(tester, save);
        expect(notes.all.single.place, here);
        expect(find.text('Near the tap'), findsOneWidget);
      });

      testWidgets('a new note can be unlinked before saving', (tester) async {
        final notes = withNotes([]);
        await open(tester, notes);
        await tap(tester, find.byTooltip('Add note'));
        await tester.enterText(find.byType(TextField).last, 'Near the tap');
        await tester.pump();
        await tap(tester, find.byType(DropdownButtonFormField<NoteLink?>));
        await tap(tester, find.text('None').last);
        await tap(tester, save);
        expect(notes.all.single.place, isNull);
        expect(find.text('Near the tap'), findsNothing);
      });

      testWidgets('changing the link takes a note off the page', (
        tester,
      ) async {
        final notes = withNotes([exampleNote('moving', place: here)]);
        await open(tester, notes);
        await tap(tester, find.text('moving'));
        await tap(tester, find.byType(DropdownButtonFormField<NoteLink?>));
        await tap(
          tester,
          find
              .text(
                ofGoal ? 'Project: ${project.title}' : 'Goal: ${goal.title}',
              )
              .last,
        );
        await tap(tester, save);
        expect(find.text(title), findsOneWidget);
        expect(find.text('moving'), findsNothing);
        expect(notes['moving']!.place, elsewhere);
      });

      testWidgets('archiving a note can be undone', (tester) async {
        final notes = withNotes([exampleNote('old', place: here)]);
        await open(tester, notes);
        await tap(tester, find.text('old'));
        await tap(tester, find.byTooltip('Archive'));
        expect(find.text('Archived: old'), findsOneWidget);
        expect(find.text('Notes'), findsNothing);
        await tap(tester, find.text('Undo'));
        expect(find.text('Notes'), findsOneWidget);
      });

      testWidgets('says so when the notes cannot be loaded', (tester) async {
        await open(tester, BrokenNoteDataAccess());
        expect(find.textContaining('could not be loaded'), findsOneWidget);
        expect(find.textContaining('disk is broken'), findsOneWidget);
      });

      testWidgets('the buttons fit on a small phone with a long title', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await open(tester, withNotes([]));
        final long = 'long title ' * 20;
        if (ofGoal) {
          await goals.edit('g', title: long, snooze: false);
        } else {
          await projects.edit(
            'p',
            title: long,
            goalId: null,
            endDate: null,
            snooze: false,
          );
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        for (final button in ['Add note', 'Pin', 'Edit ${type.name}']) {
          final box = tester.getRect(find.byTooltip(button));
          expect(box.left, greaterThan(56), reason: button);
          expect(box.right, lessThanOrEqualTo(320), reason: button);
        }
      });

      for (final (count, words) in [
        (0, null),
        (1, 'Its note stays, in Miscellaneous notes. This cannot'),
        (3, 'Its 3 notes stay, in Miscellaneous notes. This cannot'),
      ]) {
        testWidgets('deleting it says what happens to $count notes', (
          tester,
        ) async {
          if (ofGoal) {
            goals.save(exampleGoal('g', title: title, linkedNotes: count));
          } else {
            projects.save(
              exampleProject('p', title: title, linkedNotes: count),
            );
          }
          await open(tester, withNotes([]));
          await tap(tester, find.byTooltip('Edit ${type.name}'));
          await tap(tester, find.byTooltip('Delete'));
          expect(
            find.textContaining(words ?? 'stay'),
            words == null ? findsNothing : findsOneWidget,
          );
        });
      }
    });
  }
}
