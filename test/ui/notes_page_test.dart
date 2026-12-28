import 'dart:async';

import 'package:collector/domain/day.dart';
import 'package:collector/domain/note_data_access.dart';
import 'package:collector/ui/inbox_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'come_back.dart';
import 'examples.dart';
import 'fake_goal_data_access.dart';
import 'fake_note_data_access.dart';
import 'fake_project_data_access.dart';
import 'fake_settings_data_access.dart';
import 'fake_shortlist_data_access.dart';
import 'fake_todo_data_access.dart';

/// A list that never arrives, or fails to.
class BrokenNoteDataAccess extends FakeNoteDataAccess {
  final list = StreamController<NoteList>();

  @override
  Stream<NoteList> watchMiscellaneous() => list.stream;
}

void main() {
  late Day today;
  setUp(() => today = Day(2026, 12, 25));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens Miscellaneous notes from the Inbox.
  Future<void> open(
    WidgetTester tester,
    FakeNoteDataAccess notes, {
    bool settle = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: InboxPage(
          todos: FakeTodoDataAccess(),
          notes: notes,
          goals: FakeGoalDataAccess(),
          projects: FakeProjectDataAccess(),
          shortlist: FakeShortlistDataAccess(),
          settings: FakeSettingsDataAccess(),
          today: () => today,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Miscellaneous notes'));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Miscellaneous notes'), findsOneWidget);
  }

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  testWidgets('shows progress until the list arrives', (tester) async {
    await open(tester, BrokenNoteDataAccess(), settle: false);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('says so when the list cannot be loaded', (tester) async {
    final notes = BrokenNoteDataAccess();
    await open(tester, notes, settle: false);
    notes.list.addError(StateError('disk is broken'));
    await tester.pumpAndSettle();
    expect(find.text('Your notes could not be loaded'), findsOneWidget);
    expect(find.textContaining('disk is broken'), findsOneWidget);
  });

  testWidgets('says so when there are none', (tester) async {
    await open(tester, FakeNoteDataAccess());
    expect(find.text('No miscellaneous notes'), findsOneWidget);
  });

  testWidgets('lists only notes without a link, last edited first', (
    tester,
  ) async {
    final goal = exampleGoal('Goal');
    final project = exampleProject('Project');
    await open(
      tester,
      FakeNoteDataAccess([
        exampleNote('older', day: 3),
        exampleNote('newer', day: 4),
        exampleNote('of the goal', place: placeOfGoal(goal)),
        exampleNote('of the project', place: placeOfProject(project)),
      ]),
    );
    expect(find.byType(ListTile), findsNWidgets(2));
    expect(top(tester, 'newer'), lessThan(top(tester, 'older')));
  });

  testWidgets('a row shows the title, the text and the day', (tester) async {
    await open(
      tester,
      FakeNoteDataAccess([
        exampleNote('a', title: 'Tap', content: 'Not in the shade', day: 25),
        exampleNote('b', content: 'No title here', day: 24),
        exampleNote('c', title: 'Only a title', content: '', day: 23),
      ]),
    );
    expect(top(tester, 'Tap'), lessThan(top(tester, 'Not in the shade')));
    expect(find.text('Edited today'), findsOneWidget);
    expect(find.text('No title here'), findsOneWidget);
    expect(find.text('Edited Thu, Dec 24'), findsOneWidget);
    expect(find.text('Only a title'), findsOneWidget);
    expect(find.text('Edited Wed, Dec 23'), findsOneWidget);
    expect(find.text(''), findsNothing);
  });

  testWidgets('a row shows two lines, without the blank ones', (tester) async {
    final long = 'long text ' * 1000;
    await open(
      tester,
      FakeNoteDataAccess([
        exampleNote('a', content: 'One\n\n  \nTwo\nThree'),
        exampleNote('b', content: long),
        exampleNote('c', content: 'short'),
      ]),
    );
    expect(find.text('One\nTwo'), findsOneWidget);
    final oneLine = tester.getSize(find.text('short')).height;
    expect(tester.getSize(find.text(long)).height, oneLine * 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('works out the day again when the app is reopened', (
    tester,
  ) async {
    await open(tester, FakeNoteDataAccess([exampleNote('a', day: 25)]));
    expect(find.text('Edited today'), findsOneWidget);
    today = Day(2026, 12, 26);
    await comeBack(tester);
    expect(find.text('Edited Fri, Dec 25'), findsOneWidget);
  });

  testWidgets('archived notes are folded up, and can be opened', (
    tester,
  ) async {
    await open(
      tester,
      FakeNoteDataAccess([
        exampleNote('old 1', archived: true, day: 1),
        exampleNote('old 2', archived: true, day: 2),
      ]),
    );
    expect(find.text('No miscellaneous notes'), findsOneWidget);
    expect(find.text('old 1'), findsNothing);
    await tap(tester, find.text('Archived'));
    expect(top(tester, 'old 2'), lessThan(top(tester, 'old 1')));
    await tap(tester, find.text('old 1'));
    expect(find.text('Edit note'), findsOneWidget);
    await tap(tester, find.byTooltip('Put back'));
    expect(find.text('Put back: old 1'), findsOneWidget);
    expect(find.text('No miscellaneous notes'), findsNothing);
  });

  testWidgets('a new note appears at the top', (tester) async {
    final notes = FakeNoteDataAccess([exampleNote('older')]);
    await open(tester, notes);
    await tap(tester, find.byTooltip('Add note'));
    expect(find.text('New note'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Just now');
    await tester.pump();
    await tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(find.text('New note'), findsNothing);
    expect(top(tester, 'Just now'), lessThan(top(tester, 'older')));
    expect(notes.all.last.place, isNull);
  });

  testWidgets('both pages fit on a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(
      tester,
      FakeNoteDataAccess([exampleNote('a', title: 'long title ' * 50)]),
    );
    expect(find.byTooltip('Add note'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Miscellaneous notes'), findsOneWidget);
    expect(find.byTooltip('Open archive'), findsOneWidget);
    expect(find.byTooltip('Open settings'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
