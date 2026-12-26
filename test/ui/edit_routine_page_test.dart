import 'package:collector/domain/day.dart';
import 'package:collector/domain/routine.dart';
import 'package:collector/ui/routines_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_routine_data_access.dart';
import 'fake_settings_data_access.dart';
import 'fake_shortlist_data_access.dart';

void main() {
  late FakeRoutineDataAccess routines;
  late Routine original;
  setUp(() {
    original = Routine(
      id: 'a',
      title: 'Laundry',
      lastDone: DateTime(2026, 12, 21, 18, 45).toUtc(),
      pinned: false,
      archived: false,
      createdAt: DateTime.utc(2026, 12),
      lastEditedAt: DateTime.utc(2026, 12),
    );
    routines = FakeRoutineDataAccess([original]);
  });

  final editPage = find.text('Edit routine');
  final titleBox = find.byType(TextField);
  final save = find.widgetWithText(FilledButton, 'Save');

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens the Routines page, then the routine.
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RoutinesPage(
          shortlist: FakeShortlistDataAccess(),
          routines: routines,
          settings: FakeSettingsDataAccess(),
          today: () => Day(2026, 12, 25),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Laundry'));
    expect(editPage, findsOneWidget);
  }

  /// Picks [day] of the month shown in the date picker.
  Future<void> pick(WidgetTester tester, int day) async {
    await tap(tester, find.byTooltip('Last done'));
    await tester.tap(find.text('$day'));
    await tap(tester, find.text('OK'));
  }

  bool canSave(WidgetTester tester) =>
      tester.widget<FilledButton>(save).onPressed != null;

  testWidgets('shows the routine as it is', (tester) async {
    await open(tester);
    expect(tester.widget<TextField>(titleBox).controller!.text, 'Laundry');
    expect(find.text('Mon, Dec 21'), findsOneWidget);
    expect(canSave(tester), isFalse);
  });

  testWidgets('saves a new title and day, and moves it in the list', (
    tester,
  ) async {
    routines.save(
      Routine(
        id: 'b',
        title: 'Dishes',
        lastDone: DateTime(2026, 12, 19, 9).toUtc(),
        pinned: false,
        archived: false,
        createdAt: DateTime.utc(2026, 12),
        lastEditedAt: DateTime.utc(2026, 12),
      ),
    );
    await open(tester);
    await tester.enterText(titleBox, ' Do the\nlaundry ');
    await pick(tester, 17);
    expect(find.text('Thu, Dec 17'), findsOneWidget);
    await tap(tester, save);

    expect(editPage, findsNothing);
    expect(routines['a']!.title, 'Do the laundry');
    expect(find.text('Last done 8 days ago'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Do the laundry')).dy,
      lessThan(tester.getTopLeft(find.text('Dishes')).dy),
    );
  });

  testWidgets('saving only a new title keeps the exact time', (tester) async {
    await open(tester);
    await tester.enterText(titleBox, 'Do the laundry');
    await tester.pump();
    await tap(tester, save);
    expect(routines['a']!.title, 'Do the laundry');
    expect(routines['a']!.lastDone, original.lastDone);
  });

  testWidgets('can remove the day', (tester) async {
    await open(tester);
    await tap(tester, find.byTooltip('Remove last done'));
    await tap(tester, save);
    expect(routines['a']!.lastDone, isNull);
    expect(find.text('Not done yet'), findsOneWidget);
  });

  testWidgets('can set a day on one that was never done', (tester) async {
    await routines.restoreLastDone('a', null);
    await open(tester);
    expect(find.byTooltip('Remove last done'), findsNothing);
    await pick(tester, 24);
    await tap(tester, save);
    expect(find.text('Last done yesterday'), findsOneWidget);
  });

  testWidgets('today can be picked, but not a day in the future', (
    tester,
  ) async {
    await open(tester);
    await pick(tester, 26);
    expect(find.text('Mon, Dec 21'), findsOneWidget, reason: 'not changed');
    expect(canSave(tester), isFalse);
    await pick(tester, 25);
    expect(find.text('Today'), findsOneWidget);
    expect(canSave(tester), isTrue);
  });

  testWidgets('the picker opens when the saved day is in the future', (
    tester,
  ) async {
    await routines.restoreLastDone('a', DateTime(2026, 12, 28, 9).toUtc());
    await open(tester);
    await tap(tester, find.byTooltip('Last done'));
    expect(tester.takeException(), isNull);
    await tap(tester, find.text('OK'));
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets('cannot be saved with a blank title', (tester) async {
    await open(tester);
    await tester.enterText(titleBox, '  ');
    await tester.pump();
    expect(find.text('A routine needs a title'), findsOneWidget);
    expect(canSave(tester), isFalse);
  });

  testWidgets('a failed save keeps the changes and says so', (tester) async {
    await open(tester);
    await pick(tester, 17);
    routines.failing = true;
    await tap(tester, save);
    expect(editPage, findsOneWidget);
    expect(find.text('Thu, Dec 17'), findsOneWidget);
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    expect(routines['a'], original);
  });

  testWidgets('leaving asks first only when the day was changed', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.byType(BackButton));
    expect(editPage, findsNothing);

    await tap(tester, find.text('Laundry'));
    await pick(tester, 17);
    await tap(tester, find.byType(BackButton));
    expect(find.text('Discard your changes?'), findsOneWidget);
    await tap(tester, find.text('Discard'));
    expect(editPage, findsNothing);
    expect(routines['a'], original);
  });

  testWidgets('archiving can be undone and keeps when it was last done', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.byTooltip('Archive'));
    expect(editPage, findsNothing);
    expect(find.text('Archived: Laundry'), findsOneWidget);
    expect(find.text('You have no routines yet'), findsOneWidget);
    await tap(tester, find.text('Undo'));
    expect(find.text('Last done 4 days ago'), findsOneWidget);
    expect(routines['a']!.lastDone, original.lastDone);
    expect(routines.putBacks, [(id: 'a', undo: true)]);
  });

  testWidgets('deleting happens only after confirming', (tester) async {
    await open(tester);
    await tap(tester, find.byTooltip('Delete'));
    expect(find.text('Delete this routine?'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(routines['a'], original);
    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(routines['a'], isNull);
    expect(find.text('Deleted: Laundry'), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
  });
}
