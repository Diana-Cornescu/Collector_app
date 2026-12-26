import 'dart:async';

import 'package:collector/domain/pin_limit.dart';
import 'package:collector/ui/settings_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_settings_data_access.dart';

/// Settings that never arrive, or fail to.
class BrokenSettingsDataAccess extends FakeSettingsDataAccess {
  final limit = StreamController<int>();

  @override
  Stream<int> watchMaxPins() => limit.stream;
}

void main() {
  Future<void> open(
    WidgetTester tester,
    FakeSettingsDataAccess settings,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: SettingsPage(settings: settings)),
    );
    await tester.pump();
  }

  final lower = find.byTooltip('Lower the limit');
  final raise = find.byTooltip('Raise the limit');
  bool isOn(WidgetTester tester, IconData icon) =>
      tester
          .widget<IconButton>(find.widgetWithIcon(IconButton, icon))
          .onPressed !=
      null;

  testWidgets('shows progress, then says so if they cannot be loaded', (
    tester,
  ) async {
    final settings = BrokenSettingsDataAccess();
    await open(tester, settings);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    settings.limit.addError(StateError('disk is broken'));
    await tester.pump();
    expect(find.text('Your settings could not be loaded'), findsOneWidget);
    expect(find.textContaining('disk is broken'), findsOneWidget);
  });

  testWidgets('shows the pin limit and saves each change', (tester) async {
    final settings = FakeSettingsDataAccess();
    await open(tester, settings);
    expect(find.text('Pin limit'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    await tester.tap(raise);
    await tester.pump();
    expect(find.text('5'), findsOneWidget);
    expect(settings.maxPins, 5);
    await tester.tap(lower);
    await tester.pump();
    await tester.tap(lower);
    await tester.pump();
    expect(find.text('3'), findsOneWidget);
    expect(settings.maxPins, 3);
  });

  testWidgets('stops at the lowest and highest limit', (tester) async {
    await open(tester, FakeSettingsDataAccess(maxPins: 2));
    await tester.tap(lower);
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    expect(isOn(tester, Icons.remove), isFalse);
    expect(isOn(tester, Icons.add), isTrue);
    for (var i = 0; i < 9; i++) {
      await tester.tap(raise);
      await tester.pump();
    }
    expect(find.text('10'), findsOneWidget);
    expect(isOn(tester, Icons.remove), isTrue);
    expect(isOn(tester, Icons.add), isFalse);
  });

  for (final (pins, message) in [
    (
      {PinnableType.routine: 4},
      'Routines has more than 3 pins. Unpin something there first.',
    ),
    (
      {PinnableType.todo: 4, PinnableType.goal: 3, PinnableType.project: 4},
      'Inbox and Projects have more than 3 pins. '
          'Unpin something there first.',
    ),
    (
      {for (final type in PinnableType.values) type: 4},
      'Inbox, Goals, Projects and Routines have more than 3 pins. '
          'Unpin something there first.',
    ),
  ]) {
    testWidgets('refuses a limit below the pins: $message', (tester) async {
      final settings = FakeSettingsDataAccess(pins: pins);
      await open(tester, settings);
      await tester.tap(lower);
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(settings.maxPins, 4);
    });
  }

  testWidgets('keeps the limit and says so when it cannot be saved', (
    tester,
  ) async {
    await open(tester, FakeSettingsDataAccess()..failing = true);
    await tester.tap(raise);
    await tester.pumpAndSettle();
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
  });
}
