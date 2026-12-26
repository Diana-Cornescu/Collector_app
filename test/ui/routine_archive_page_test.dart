import 'package:collector/domain/day.dart';
import 'package:collector/domain/routine.dart';
import 'package:collector/ui/routines_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_routine_data_access.dart';
import 'fake_settings_data_access.dart';
import 'fake_shortlist_data_access.dart';

/// Last done on 1 December 2026, and archived at noon on [day] of that month.
Routine routine(String title, {int day = 2}) => Routine(
  id: title,
  title: title,
  lastDone: DateTime(2026, 12, 1, 9).toUtc(),
  pinned: false,
  archived: true,
  createdAt: DateTime(2026, 11).toUtc(),
  lastEditedAt: DateTime(2026, 12, day, 12).toUtc(),
);

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens the Routines page, then its archive.
  Future<void> open(WidgetTester tester, FakeRoutineDataAccess routines) async {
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
    await tap(tester, find.byTooltip('Open archive'));
    expect(find.widgetWithText(AppBar, 'Archive'), findsOneWidget);
  }

  Finder row(String title) => find.widgetWithText(ListTile, title);
  Finder inRow(String title, Finder finder) =>
      find.descendant(of: row(title), matching: finder);

  testWidgets('says so when there is nothing in it', (tester) async {
    await open(tester, FakeRoutineDataAccess());
    expect(find.text('Your archive is empty'), findsOneWidget);
    expect(find.text('Routines you archive appear here.'), findsOneWidget);
  });

  testWidgets('lists the latest first', (tester) async {
    await open(
      tester,
      FakeRoutineDataAccess([routine('older'), routine('latest', day: 25)]),
    );
    expect(
      tester.getTopLeft(row('latest')).dy,
      lessThan(tester.getTopLeft(row('older')).dy),
    );
    expect(inRow('latest', find.text('Archived · Today')), findsOneWidget);
  });

  testWidgets('putting back keeps when it was last done', (tester) async {
    final routines = FakeRoutineDataAccess([routine('a'), routine('b')]);
    await open(tester, routines);
    await tap(tester, inRow('a', find.byTooltip('Put back in the routines')));
    expect(routines.putBacks, [(id: 'a', undo: false)]);
    expect(row('a'), findsNothing);
    expect(row('b'), findsOneWidget);
    expect(find.text('Back in your routines: a'), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    expect(inRow('a', find.text('Last done 24 days ago')), findsOneWidget);
  });

  testWidgets('deleting happens only after confirming', (tester) async {
    final routines = FakeRoutineDataAccess([routine('a')]);
    await open(tester, routines);
    await tap(tester, find.byTooltip('Delete'));
    expect(find.text('Delete this routine?'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(routines['a'], isNotNull);
    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(routines['a'], isNull);
    expect(find.text('Your archive is empty'), findsOneWidget);
  });
}
