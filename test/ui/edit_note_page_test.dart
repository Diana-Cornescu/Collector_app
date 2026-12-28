import 'dart:async';

import 'package:collector/domain/day.dart';
import 'package:collector/domain/goal.dart';
import 'package:collector/domain/note.dart';
import 'package:collector/ui/edit_note_page.dart';
import 'package:collector/ui/notes_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'examples.dart';
import 'fake_goal_data_access.dart';
import 'fake_note_data_access.dart';
import 'fake_project_data_access.dart';

class BrokenGoalDataAccess extends FakeGoalDataAccess {
  @override
  Stream<List<Goal>> watchOpen() => Stream.error(StateError('disk is broken'));
}

void main() {
  late FakeGoalDataAccess goals;
  late FakeProjectDataAccess projects;
  late FakeNoteDataAccess notes;
  final original = exampleNote('n', title: 'Tap', content: 'Near\nthe tap');

  setUp(() {
    goals = FakeGoalDataAccess([
      exampleGoal('g1', title: 'grow vegetables'),
      exampleGoal('g2', title: 'Get a job', snooze: true),
      exampleGoal('g3', title: 'Old goal', archived: true),
    ]);
    projects = FakeProjectDataAccess([
      exampleProject('p1', title: 'Paint the hallway'),
      exampleProject('p2', title: 'build a garden bed'),
      exampleProject('p3', title: 'Old project', archived: true),
    ]);
    notes = FakeNoteDataAccess([original], goals, projects);
  });

  final titleBox = find.byType(TextField).first;
  final textBox = find.byType(TextField).last;
  final save = find.widgetWithText(FilledButton, 'Save');
  final picker = find.byType(DropdownButtonFormField<NoteLink?>);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, Finder box, String text) async {
    await tester.enterText(box, text);
    await tester.pump();
  }

  Future<void> openPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: NotesPage(
          notes: notes,
          goals: goals,
          projects: projects,
          today: () => Day(2026, 12, 25),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openNote(WidgetTester tester) async {
    await openPage(tester);
    await tap(tester, find.text('Tap'));
    expect(find.text('Edit note'), findsOneWidget);
  }

  Future<void> openNew(WidgetTester tester) async {
    await openPage(tester);
    await tap(tester, find.byTooltip('Add note'));
    expect(find.text('New note'), findsOneWidget);
  }

  Future<void> pick(WidgetTester tester, String place) async {
    await tap(tester, picker);
    await tap(tester, find.text(place).last);
  }

  bool canSave(WidgetTester tester) =>
      tester.widget<FilledButton>(save).onPressed != null;

  bool hasFocus(WidgetTester tester, Finder box) => tester
      .widget<EditableText>(
        find.descendant(of: box, matching: find.byType(EditableText)),
      )
      .focusNode
      .hasFocus;

  group('a new note', () {
    testWidgets('starts in the text, with only what it needs', (tester) async {
      await openNew(tester);
      expect(hasFocus(tester, textBox), isTrue);
      expect(find.text('Title (optional)'), findsOneWidget);
      expect(find.byTooltip('Archive'), findsNothing);
      expect(find.byTooltip('Delete'), findsNothing);
      expect(canSave(tester), isFalse);
    });

    testWidgets('can have a title, text or both, but not neither', (
      tester,
    ) async {
      for (final (title, text) in [('Tap', ''), ('', 'Near'), ('Tap', 'By')]) {
        await openNew(tester);
        await type(tester, textBox, ' \n ');
        await type(tester, titleBox, '  ');
        expect(canSave(tester), isFalse);
        await type(tester, titleBox, title);
        await type(tester, textBox, text);
        await tap(tester, save);
        expect(find.text('New note'), findsNothing);
        final note = notes.all.last;
        expect((note.title, note.content), (title, text));
      }
    });

    testWidgets('keeps line breaks in the text', (tester) async {
      await openNew(tester);
      final box = tester.widget<TextField>(textBox);
      expect(box.keyboardType, TextInputType.multiline);
      expect(box.maxLines, isNull);
      await type(tester, textBox, 'One\n\n  Two\n');
      await tap(tester, save);
      expect(notes.all.last.content, 'One\n\n  Two');
    });

    testWidgets('leaving an empty one asks nothing', (tester) async {
      await openNew(tester);
      await type(tester, textBox, ' \n');
      await pick(tester, 'Goal: Get a job');
      await tap(tester, find.byType(BackButton));
      expect(find.text('New note'), findsNothing);
      expect(notes.all, [original]);
    });

    testWidgets('leaving asks first once something was written', (
      tester,
    ) async {
      await openNew(tester);
      await type(tester, textBox, 'Near');
      await tap(tester, find.byType(BackButton));
      expect(find.text('Discard this note?'), findsOneWidget);
      await tap(tester, find.text('Cancel'));
      expect(find.text('Near'), findsOneWidget);
      await tap(tester, find.byType(BackButton));
      await tap(tester, find.text('Discard'));
      expect(find.text('New note'), findsNothing);
      expect(notes.all, [original]);
    });

    testWidgets('a failed save keeps the title and text', (tester) async {
      await openNew(tester);
      await type(tester, titleBox, 'Where');
      await type(tester, textBox, 'Near');
      notes.failing = true;
      await tap(tester, save);
      expect(find.text('That could not be saved. Try again.'), findsOneWidget);
      expect(find.text('Where'), findsOneWidget);
      expect(find.text('Near'), findsOneWidget);
      notes.failing = false;
      await tap(tester, save);
      expect(notes.all.last.name, 'Where');
    });

    testWidgets('saving twice quickly adds it once', (tester) async {
      await openNew(tester);
      await type(tester, textBox, 'Near');
      notes.addWaitsFor = Completer();
      await tester.tap(save);
      await tester.pump();
      await tester.tap(save, warnIfMissed: false);
      notes.addWaitsFor!.complete();
      await tester.pumpAndSettle();
      expect(notes.all, hasLength(2));
    });
  });

  group('an existing note', () {
    testWidgets('shows it whole, with the keyboard closed', (tester) async {
      await openNote(tester);
      expect(find.text('Near\nthe tap'), findsOneWidget);
      expect(find.text('None'), findsOneWidget);
      expect(hasFocus(tester, titleBox), isFalse);
      expect(hasFocus(tester, textBox), isFalse);
      expect(canSave(tester), isFalse);
    });

    testWidgets('can be saved only when something changed', (tester) async {
      await openNote(tester);
      await type(tester, textBox, 'Near\nthe tap\n\n');
      expect(canSave(tester), isFalse);
      await type(tester, textBox, 'In the shade');
      expect(canSave(tester), isTrue);
      await tap(tester, save);
      expect(notes['n']!.content, 'In the shade');
      expect(find.text('In the shade'), findsOneWidget);
    });

    testWidgets('leaving asks first only with changes', (tester) async {
      await openNote(tester);
      await tap(tester, find.byType(BackButton));
      expect(find.text('Edit note'), findsNothing);
      await tap(tester, find.text('Tap'));
      await pick(tester, 'Goal: Get a job');
      await tap(tester, find.byType(BackButton));
      expect(find.text('Discard your changes?'), findsOneWidget);
      await tap(tester, find.text('Discard'));
      expect(notes['n'], original);
    });

    testWidgets('archiving can be undone', (tester) async {
      await openNote(tester);
      await tap(tester, find.byTooltip('Archive'));
      expect(find.text('Archived: Tap'), findsOneWidget);
      expect(notes['n']!.archived, isTrue);
      await tap(tester, find.text('Undo'));
      expect(notes['n']!.archived, isFalse);
      expect(notes.putBacks, [(id: 'n', undo: true)]);
    });

    testWidgets('deleting happens only after confirming', (tester) async {
      await openNote(tester);
      await tap(tester, find.byTooltip('Delete'));
      expect(find.text('Delete this note?'), findsOneWidget);
      await tap(tester, find.text('Cancel'));
      expect(notes['n'], original);
      await tap(tester, find.byTooltip('Delete'));
      await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
      expect(notes['n'], isNull);
      expect(find.text('Deleted: Tap'), findsOneWidget);
    });

    testWidgets('an archived one can be changed', (tester) async {
      await notes.archive('n');
      await openPage(tester);
      await tap(tester, find.text('Archived'));
      await tap(tester, find.text('Tap'));
      await type(tester, textBox, 'In the shade');
      await tap(tester, save);
      expect(notes['n']!.content, 'In the shade');
      expect(notes['n']!.archived, isTrue);
    });
  });

  group('the link', () {
    testWidgets('offers none, then goals, then projects', (tester) async {
      await openNote(tester);
      final options = tester
          .widget<DropdownButton<NoteLink?>>(
            find.byType(DropdownButton<NoteLink?>),
          )
          .items!
          .map((item) => (item.child as Text).data);
      expect(options, [
        'None',
        'Goal: Get a job',
        'Goal: grow vegetables',
        'Project: build a garden bed',
        'Project: Paint the hallway',
      ]);
    });

    testWidgets('moves the note off this page', (tester) async {
      await openNote(tester);
      await pick(tester, 'Project: Paint the hallway');
      expect(canSave(tester), isTrue);
      await tap(tester, save);
      expect(find.text('Tap'), findsNothing);
      expect(notes['n']!.place!.link, (type: LinkType.project, id: 'p1'));
    });

    testWidgets('can be chosen for a new note', (tester) async {
      await openNew(tester);
      await type(tester, textBox, 'Near');
      await pick(tester, 'Goal: grow vegetables');
      await tap(tester, save);
      expect(notes.all.last.place!.link, (type: LinkType.goal, id: 'g1'));
    });

    testWidgets('to something archived is kept and marked', (tester) async {
      final note = exampleNote('old', place: placeOfGoal(goals['g3']!));
      notes.save(note);
      await tester.pumpWidget(
        MaterialApp(
          home: EditNotePage(
            note: note,
            notes: notes,
            goals: goals,
            projects: projects,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Goal: Old goal (archived)'), findsOneWidget);
      expect(canSave(tester), isFalse);
      await type(tester, textBox, 'In the shade');
      await tap(tester, save);
      expect(notes['old']!.place, placeOfGoal(goals['g3']!));
    });

    testWidgets('that cannot be loaded says so, and is kept', (tester) async {
      goals = BrokenGoalDataAccess();
      await openNote(tester);
      expect(
        find.text('Some goals or projects could not be loaded'),
        findsOneWidget,
      );
      await type(tester, textBox, 'In the shade');
      await tap(tester, save);
      expect(notes['n']!.content, 'In the shade');
    });
  });

  testWidgets('a very long note scrolls and can be saved on a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openNew(tester);
    await type(tester, titleBox, 'long title ' * 20);
    await type(tester, textBox, 'line\n' * 500);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      save,
      3000,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 100,
    );
    await tap(tester, save);
    expect(notes.all, hasLength(2));
  });
}
