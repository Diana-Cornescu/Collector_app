import 'dart:async';

import 'package:collector/domain/day.dart';
import 'package:collector/domain/draft_capture.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/ui/capture_bar.dart';
import 'package:collector/ui/inbox_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_draft_capture_data_access.dart';
import 'fake_todo_data_access.dart';

void main() {
  late FakeTodoDataAccess todos;
  late FakeDraftCaptureDataAccess drafts;
  setUp(() {
    todos = FakeTodoDataAccess();
    drafts = FakeDraftCaptureDataAccess();
  });

  final box = find.byType(TextField);
  final addButton = find.widgetWithIcon(IconButton, Icons.add);
  final dateButton = find.byTooltip('Due date');

  // A new key each time, so opening again acts like restarting the app.
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: InboxPage(
          todos: todos,
          drafts: drafts,
          today: () => Day(2026, 12, 25),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String text(WidgetTester tester) =>
      tester.widget<TextField>(box).controller!.text;

  Future<void> pressEnter(WidgetTester tester) async {
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  bool canAdd(WidgetTester tester) =>
      tester.widget<IconButton>(addButton).onPressed != null;

  testWidgets('the keyboard opens only when the box is tapped', (tester) async {
    await open(tester);
    expect(tester.testTextInput.isVisible, isFalse);
    await tester.tap(box);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('Enter saves, clears the box and keeps the keyboard', (
    tester,
  ) async {
    await open(tester);
    for (final title in ['Buy milk', 'Buy bread']) {
      await tester.enterText(box, title);
      await pressEnter(tester);
      expect(find.widgetWithText(ListTile, title), findsOneWidget);
      expect(text(tester), isEmpty);
      expect(tester.testTextInput.isVisible, isTrue);
    }
    expect(todos.all, hasLength(2));
  });

  testWidgets('the add button does the same', (tester) async {
    await open(tester);
    await tester.enterText(box, 'Buy milk');
    await tester.pump();
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Buy milk'), findsOneWidget);
    expect(text(tester), isEmpty);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('blank text cannot be added', (tester) async {
    await open(tester);
    expect(canAdd(tester), isFalse);
    for (final blank in ['', '   ', '\n']) {
      await tester.enterText(box, blank);
      await pressEnter(tester);
      expect(canAdd(tester), isFalse);
    }
    expect(todos.all, isEmpty);
    await tester.enterText(box, 'a');
    await tester.pump();
    expect(canAdd(tester), isTrue);
  });

  testWidgets('several pasted lines become one to-do', (tester) async {
    await open(tester);
    await tester.enterText(box, 'milk\neggs');
    await pressEnter(tester);
    expect(todos.all.single.title, 'milk eggs');
  });

  testWidgets('adding twice quickly saves once', (tester) async {
    await open(tester);
    todos.addWaitsFor = Completer();
    await tester.enterText(box, 'Buy milk');
    await tester.pump();
    await tester.tap(addButton);
    await tester.tap(addButton);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    todos.addWaitsFor!.complete();
    await tester.pumpAndSettle();
    expect(todos.all, hasLength(1));
  });

  testWidgets('text typed while the last one is saving is kept', (
    tester,
  ) async {
    await open(tester);
    todos.addWaitsFor = Completer();
    await tester.enterText(box, 'Buy milk');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.enterText(box, 'Buy milkBuy br');
    todos.addWaitsFor!.complete();
    await tester.pumpAndSettle();
    expect(todos.all.single.title, 'Buy milk');
    expect(text(tester), 'Buy br');
    expect(drafts.draft.title, 'Buy br');
  });

  testWidgets('the flag button goes from none to one to two and back', (
    tester,
  ) async {
    await open(tester);
    for (final (now, next) in [
      ('No flags', Priority.oneFlag),
      ('One flag', Priority.twoFlags),
      ('Two flags', Priority.none),
    ]) {
      await tester.tap(find.byTooltip(now));
      await tester.pumpAndSettle();
      expect(drafts.draft.priority, next);
    }
    expect(find.byTooltip('No flags'), findsOneWidget);
  });

  testWidgets('flags and date are saved, then reset', (tester) async {
    await open(tester);
    await tester.enterText(box, 'Buy milk');
    await tester.tap(find.byTooltip('No flags'));
    await tester.pumpAndSettle();
    await tester.tap(dateButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('28'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Mon, Dec 28'), findsOneWidget);

    await tester.tap(addButton);
    await tester.pumpAndSettle();
    final saved = todos.all.single;
    expect(saved.priority, Priority.oneFlag);
    expect(saved.dueDate, Day(2026, 12, 28));

    await tester.enterText(box, 'Buy bread');
    await pressEnter(tester);
    final next = todos.all.last;
    expect(next.title, 'Buy bread');
    expect(next.priority, Priority.none);
    expect(next.dueDate, isNull);
  });

  testWidgets('the date can be removed, and cancelling keeps it', (
    tester,
  ) async {
    drafts.draft = DraftCapture(dueDate: Day(2026, 12, 28));
    await open(tester);
    await tester.tap(dateButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Mon, Dec 28'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove due date'));
    await tester.pumpAndSettle();
    expect(find.text('Mon, Dec 28'), findsNothing);
    expect(drafts.draft, const DraftCapture());
  });

  testWidgets('everything entered is back after a restart', (tester) async {
    await open(tester);
    await tester.enterText(box, ' half-typ');
    await tester.tap(find.byTooltip('No flags'));
    await tester.pumpAndSettle();
    drafts.draft = DraftCapture(
      title: drafts.draft.title,
      priority: drafts.draft.priority,
      dueDate: Day(2026, 12, 28),
    );

    await open(tester);
    expect(text(tester), ' half-typ');
    expect(find.byTooltip('One flag'), findsOneWidget);
    expect(find.text('Mon, Dec 28'), findsOneWidget);
    expect(canAdd(tester), isTrue);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('an added to-do does not come back as a draft', (tester) async {
    await open(tester);
    await tester.enterText(box, 'Buy milk');
    await pressEnter(tester);
    expect(drafts.draft, const DraftCapture());
    await open(tester);
    expect(text(tester), isEmpty);
  });

  testWidgets('a failed save keeps the text and says so', (tester) async {
    await open(tester);
    todos.failing = true;
    await tester.enterText(box, 'Buy milk');
    await pressEnter(tester);
    expect(text(tester), 'Buy milk');
    expect(drafts.draft.title, 'Buy milk');
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);

    todos.failing = false;
    await pressEnter(tester);
    expect(todos.all.single.title, 'Buy milk');
    expect(text(tester), isEmpty);
  });

  testWidgets('still captures when the draft cannot be read or saved', (
    tester,
  ) async {
    drafts.failing = true;
    await open(tester);
    await tester.enterText(box, 'Buy milk');
    await pressEnter(tester);
    expect(todos.all.single.title, 'Buy milk');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the list fills the space above the box, keyboard open or not', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await todos.add(const DraftCapture(title: 'Buy milk'));
    for (final keyboard in [0.0, 600.0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await open(tester);
      expect(
        tester.getBottomLeft(find.byType(CustomScrollView)).dy,
        tester.getTopLeft(find.byType(CaptureBar)).dy,
        reason: 'keyboard $keyboard',
      );
    }
  });

  testWidgets('long text fits on a small screen with the keyboard open', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 1136);
    tester.view.devicePixelRatio = 2;
    tester.view.viewInsets = const FakeViewPadding(bottom: 520);
    addTearDown(tester.view.reset);
    drafts.draft = DraftCapture(
      title: 'long text ' * 200,
      priority: Priority.twoFlags,
      dueDate: Day(2026, 12, 28),
    );
    await open(tester);
    expect(tester.takeException(), isNull);
    // In logical pixels: 568 high, less 260 for the keyboard.
    expect(tester.getBottomLeft(addButton).dy, lessThanOrEqualTo(308));
  });
}
