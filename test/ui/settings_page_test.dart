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
  final fewer = find.byTooltip('Fewer days');
  final more = find.byTooltip('More days');
  bool isOn(WidgetTester tester, Finder button) =>
      tester
          .widget<IconButton>(
            find.ancestor(of: button, matching: find.byType(IconButton)),
          )
          .onPressed !=
      null;

  /// The number [value] in the row called [title].
  Finder number(String title, int value) => find.descendant(
    of: find.widgetWithText(ListTile, title),
    matching: find.text('$value'),
  );
  Finder limit(int value) => number('Pin limit', value);
  Finder decay(int value) => number('Decay', value);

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
    expect(limit(4), findsOneWidget);
    await tester.tap(raise);
    await tester.pump();
    expect(limit(5), findsOneWidget);
    expect(settings.maxPins, 5);
    await tester.tap(lower);
    await tester.pump();
    await tester.tap(lower);
    await tester.pump();
    expect(limit(3), findsOneWidget);
    expect(settings.maxPins, 3);
  });

  testWidgets('stops at the lowest and highest limit', (tester) async {
    await open(tester, FakeSettingsDataAccess(maxPins: 2));
    await tester.tap(lower);
    await tester.pump();
    expect(limit(1), findsOneWidget);
    expect(isOn(tester, lower), isFalse);
    expect(isOn(tester, raise), isTrue);
    for (var i = 0; i < 9; i++) {
      await tester.tap(raise);
      await tester.pump();
    }
    expect(limit(10), findsOneWidget);
    expect(isOn(tester, lower), isTrue);
    expect(isOn(tester, raise), isFalse);
  });

  for (final (pins, message) in [
    (
      {PinnableType.routine: 4},
      'Routines has more than 3 pins. Unpin some first.',
    ),
    (
      {PinnableType.todo: 4, PinnableType.goal: 3, PinnableType.project: 4},
      'Inbox and Projects have more than 3 pins. '
          'Unpin some first.',
    ),
    (
      {for (final type in PinnableType.values) type: 4},
      'Inbox, Goals, Projects and Routines have more than 3 pins. '
          'Unpin some first.',
    ),
  ]) {
    testWidgets('refuses a limit below the pins: $message', (tester) async {
      final settings = FakeSettingsDataAccess(pins: pins);
      await open(tester, settings);
      await tester.tap(lower);
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(limit(4), findsOneWidget);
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
    expect(limit(4), findsOneWidget);
  });

  testWidgets('shows the decay setting and saves each change', (tester) async {
    final settings = FakeSettingsDataAccess();
    await open(tester, settings);
    expect(decay(3), findsOneWidget);
    await tester.tap(more);
    await tester.pump();
    expect(decay(4), findsOneWidget);
    expect(settings.decayDays, 4);
    await tester.tap(fewer);
    await tester.pump();
    await tester.tap(fewer);
    await tester.pump();
    expect(decay(2), findsOneWidget);
    expect(settings.decayDays, 2);
    expect(settings.maxPins, 4);
  });

  testWidgets('decay stops at 1 and 30 days', (tester) async {
    await open(tester, FakeSettingsDataAccess(decayDays: 2));
    await tester.tap(fewer);
    await tester.pump();
    expect(decay(1), findsOneWidget);
    expect(isOn(tester, fewer), isFalse);
    expect(isOn(tester, more), isTrue);

    await tester.pumpWidget(const SizedBox());
    await open(tester, FakeSettingsDataAccess(decayDays: 29));
    await tester.tap(more);
    await tester.pump();
    expect(decay(30), findsOneWidget);
    expect(isOn(tester, fewer), isTrue);
    expect(isOn(tester, more), isFalse);
  });

  testWidgets('keeps the decay and says so when it cannot be saved', (
    tester,
  ) async {
    await open(tester, FakeSettingsDataAccess()..failing = true);
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    expect(decay(3), findsOneWidget);
  });
}
