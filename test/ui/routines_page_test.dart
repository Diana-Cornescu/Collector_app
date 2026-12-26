import 'dart:async';

import 'package:collector/domain/day.dart';
import 'package:collector/domain/routine.dart';
import 'package:collector/ui/routines_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_routine_data_access.dart';
import 'fake_settings_data_access.dart';
import 'fake_shortlist_data_access.dart';

/// A list that never arrives, or fails to.
class BrokenRoutineDataAccess extends FakeRoutineDataAccess {
  final open = StreamController<List<Routine>>();

  @override
  Stream<List<Routine>> watchOpen() => open.stream;
}

/// A routine last done on [day] in December 2026, or never.
Routine routine(String title, {int? day}) => Routine(
  id: title,
  title: title,
  lastDone: day == null ? null : DateTime(2026, 12, day, 9).toUtc(),
  pinned: false,
  archived: false,
  createdAt: DateTime.utc(2026, 11),
  lastEditedAt: DateTime.utc(2026, 11),
);

void main() {
  var today = Day(2026, 12, 25);
  setUp(() => today = Day(2026, 12, 25));

  Future<void> open(WidgetTester tester, FakeRoutineDataAccess routines) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RoutinesPage(
          shortlist: FakeShortlistDataAccess(),
          routines: routines,
          settings: FakeSettingsDataAccess(),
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
  Finder doneButton(String title) =>
      find.descendant(of: row(title), matching: find.byTooltip('Mark as done'));
  String typed(WidgetTester tester) =>
      tester.widget<TextField>(box).controller!.text;

  /// The titles of the rows, from top to bottom.
  List<String> shown(WidgetTester tester) => [
    for (final tile in tester.widgetList<ListTile>(find.byType(ListTile)))
      (tile.title! as Text).data!,
  ];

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
      final routines = BrokenRoutineDataAccess();
      await open(tester, routines);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      routines.open.addError(StateError('disk is broken'));
      await tester.pump();
      expect(find.text('Your routines could not be loaded'), findsOneWidget);
      expect(find.textContaining('disk is broken'), findsOneWidget);
    });

    testWidgets('says so when there are no routines', (tester) async {
      await open(tester, FakeRoutineDataAccess());
      expect(find.text('You have no routines yet'), findsOneWidget);
    });

    testWidgets('shows never done first, then the stalest', (tester) async {
      await open(
        tester,
        FakeRoutineDataAccess([
          routine('recent', day: 24),
          routine('stale', day: 2),
          routine('never'),
        ]),
      );
      expect(shown(tester), ['never', 'stale', 'recent']);
    });

    testWidgets('says when each was last done', (tester) async {
      await open(
        tester,
        FakeRoutineDataAccess([
          routine('never'),
          routine('today', day: 25),
          routine('yesterday', day: 24),
          routine('two days', day: 23),
          routine('long ago', day: 1),
        ]),
      );
      expect(inRow('never', 'Not done yet'), findsOneWidget);
      expect(inRow('today', 'Last done today'), findsOneWidget);
      expect(inRow('yesterday', 'Last done yesterday'), findsOneWidget);
      expect(inRow('two days', 'Last done 2 days ago'), findsOneWidget);
      expect(inRow('long ago', 'Last done 24 days ago'), findsOneWidget);
    });

    testWidgets('catches up with the date when the app returns', (
      tester,
    ) async {
      await open(tester, FakeRoutineDataAccess([routine('a', day: 25)]));
      expect(inRow('a', 'Last done today'), findsOneWidget);
      today = Day(2026, 12, 26);
      await comeBack(tester);
      expect(inRow('a', 'Last done yesterday'), findsOneWidget);
    });

    testWidgets('cuts a very long title to two lines', (tester) async {
      final long = 'long title ' * 1000;
      await open(
        tester,
        FakeRoutineDataAccess([routine(long), routine('short')]),
      );
      expect(tester.takeException(), isNull);
      final oneLine = tester.getSize(find.text('short')).height;
      expect(tester.getSize(find.text(long)).height, oneLine * 2);
    });
  });

  group('marking as done', () {
    // The stand-in saves times in 2030, which count as today.
    testWidgets('moves it to the bottom, and undo moves it back', (
      tester,
    ) async {
      final routines = FakeRoutineDataAccess([
        routine('stale', day: 2),
        routine('middle', day: 12),
        routine('recent', day: 25),
      ]);
      await open(tester, routines);
      final before = routines['stale']!.lastDone;
      await tester.tap(doneButton('stale'));
      await tester.pumpAndSettle();
      expect(shown(tester), ['middle', 'recent', 'stale']);
      expect(inRow('stale', 'Last done today'), findsOneWidget);
      expect(find.text('Done: stale'), findsOneWidget);
      expect(doneButton('stale'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(shown(tester), ['stale', 'middle', 'recent']);
      expect(routines['stale']!.lastDone, before);
    });

    testWidgets('the first time can be undone to "Not done yet"', (
      tester,
    ) async {
      await open(tester, FakeRoutineDataAccess([routine('a')]));
      await tester.tap(doneButton('a'));
      await tester.pumpAndSettle();
      expect(inRow('a', 'Last done today'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(inRow('a', 'Not done yet'), findsOneWidget);
    });

    testWidgets('a second time on the same day is allowed', (tester) async {
      final routines = FakeRoutineDataAccess([routine('a')]);
      await open(tester, routines);
      await tester.tap(doneButton('a'));
      await tester.pumpAndSettle();
      final first = routines['a']!.lastDone!;
      await tester.tap(doneButton('a'));
      await tester.pumpAndSettle();
      expect(routines['a']!.lastDone!.isAfter(first), isTrue);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(routines['a']!.lastDone, first);
    });

    testWidgets('leaves it as it was and says so when it fails', (
      tester,
    ) async {
      final routines = FakeRoutineDataAccess([routine('a', day: 2)])
        ..failing = true;
      await open(tester, routines);
      await tester.tap(doneButton('a'));
      await tester.pumpAndSettle();
      expect(find.text('That could not be saved. Try again.'), findsOneWidget);
      expect(inRow('a', 'Last done 23 days ago'), findsOneWidget);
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
        await open(tester, FakeRoutineDataAccess());
        expect(tester.testTextInput.isVisible, isFalse);
        await tester.tap(box);
        await tester.enterText(box, ' Do the\nlaundry ');
        await tester.pump();
        await add(tester);
        await tester.pumpAndSettle();
        expect(inRow('Do the laundry', 'Not done yet'), findsOneWidget);
        expect(typed(tester), isEmpty);
        expect(tester.testTextInput.isVisible, isTrue);
      });
    }

    testWidgets('does nothing without a title', (tester) async {
      final routines = FakeRoutineDataAccess();
      await open(tester, routines);
      await tester.enterText(box, '  ');
      await tester.pump();
      expect(tester.widget<IconButton>(addButton).onPressed, isNull);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(routines.all, isEmpty);
    });

    testWidgets('keeps the text and says so when it fails', (tester) async {
      await open(tester, FakeRoutineDataAccess()..failing = true);
      await tester.enterText(box, 'Do the laundry');
      await tester.pump();
      await tester.tap(addButton);
      await tester.pumpAndSettle();
      expect(typed(tester), 'Do the laundry');
      expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    });
  });
}
