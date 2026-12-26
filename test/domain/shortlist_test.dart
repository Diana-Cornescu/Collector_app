import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/shortlist.dart';
import 'package:collector/domain/todo.dart';
import 'package:flutter_test/flutter_test.dart';

/// [added] and [reset] are times shown on the phone's clock.
ShortlistEntry entry({
  String id = 'a',
  int? ownDays,
  int defaultDays = 3,
  DateTime? added,
  DateTime? reset,
}) => ShortlistEntry(
  item: Todo(
    id: id,
    title: 'Buy milk',
    done: false,
    dueDate: null,
    priority: Priority.none,
    pinned: false,
    archived: false,
    createdAt: DateTime.utc(2026),
    lastEditedAt: DateTime.utc(2026),
  ),
  ownDays: ownDays,
  defaultDays: defaultDays,
  addedAt: (added ?? DateTime(2026, 12, 20, 12)).toUtc(),
  resetAt: reset?.toUtc(),
);

void main() {
  test('the default is 3 days, and 1 to 30 can be chosen', () {
    expect(defaultDecayDays, 3);
    expect([1, 3, 30].every(isValidDecayDays), isTrue);
    expect([-1, 0, 31].any(isValidDecayDays), isFalse);
  });

  group('days left', () {
    test('go from the full number to 1, and then it has dropped off', () {
      final item = entry(added: DateTime(2026, 12, 20, 12));
      expect(
        [
          for (var day = 20; day <= 23; day++)
            item.daysLeft(Day(2026, 12, day)),
        ],
        [3, 2, 1, 0],
      );
      expect(
        [
          for (var day = 20; day <= 23; day++)
            item.isListed(Day(2026, 12, day)),
        ],
        [true, true, true, false],
      );
    });

    test('are never below 0', () {
      expect(entry().daysLeft(Day(2027, 12, 20)), 0);
      expect(entry().fullness(Day(2027, 12, 20)), 0);
    });

    test('follow calendar days, not 24-hour periods', () {
      for (final added in [
        DateTime(2026, 12, 20),
        DateTime(2026, 12, 20, 23, 59),
      ]) {
        final item = entry(added: added);
        expect(item.daysLeft(Day(2026, 12, 20)), 3, reason: '$added');
        expect(item.daysLeft(Day(2026, 12, 21)), 2, reason: '$added');
      }
    });

    test('count across months, years and 29 February', () {
      final december = entry(added: DateTime(2026, 12, 31, 12));
      expect(december.daysLeft(Day(2027, 1, 2)), 1);
      final february = entry(added: DateTime(2028, 2, 28, 12));
      expect(february.daysLeft(Day(2028, 3, 1)), 1);
    });

    test('are not more than the full number when the clock is moved back', () {
      final item = entry(added: DateTime(2026, 12, 20, 12));
      expect(item.daysLeft(Day(2026, 12, 1)), 3);
      expect(item.fullness(Day(2026, 12, 1)), 1);
    });

    // A day has 23 or 25 hours when the clocks change. These cover the dates in
    // North America and Europe; they only bite in a time zone that has them.
    test('are right when the clocks change', () {
      for (final (month, day) in [(3, 14), (3, 28), (10, 31), (11, 7)]) {
        for (final hour in [0, 12, 23]) {
          final item = entry(added: DateTime(2027, month, day - 1, hour, 30));
          expect(item.daysLeft(Day(2027, month, day)), 2);
        }
      }
    });

    test('use the own number of an item over the setting', () {
      final item = entry(ownDays: 7, defaultDays: 3);
      expect(item.days, 7);
      expect(item.daysLeft(Day(2026, 12, 23)), 4);
      expect(entry(defaultDays: 5).daysLeft(Day(2026, 12, 23)), 2);
    });

    test('start again from the day of the reset', () {
      final item = entry(
        added: DateTime(2026, 12, 20, 12),
        reset: DateTime(2026, 12, 22, 9),
      );
      expect(item.daysLeft(Day(2026, 12, 22)), 3);
      expect(item.daysLeft(Day(2026, 12, 24)), 1);
      expect(item.isListed(Day(2026, 12, 25)), isFalse);
      expect((item.wasReset, entry().wasReset), (true, false));
    });
  });

  test('the circle empties by the share of the item, not of the setting', () {
    List<double> fullness(ShortlistEntry item) => [
      for (var day = 20; day <= 23; day++) item.fullness(Day(2026, 12, day)),
    ];
    expect(fullness(entry()), [1, 2 / 3, 1 / 3, 0]);
    expect(fullness(entry(ownDays: 7)), [1, 6 / 7, 5 / 7, 4 / 7]);
    expect(fullness(entry(ownDays: 2)), [1, 1 / 2, 0, 0]);
    expect(fullness(entry(ownDays: 1)), [1, 0, 0, 0]);
  });

  test('more days is less decay, and fewer is more', () {
    expect(entry(ownDays: 4).decay, Decay.less);
    expect(entry(ownDays: 2).decay, Decay.more);
    expect(entry(ownDays: 3).decay, Decay.usual);
    expect(entry().decay, Decay.usual);
    // The setting was changed after the item got its own number.
    expect(entry(ownDays: 4, defaultDays: 10).decay, Decay.more);
    expect(entry(ownDays: 4, defaultDays: 4).decay, Decay.usual);
  });

  group('order', () {
    List<String> order(List<ShortlistEntry> entries, Day today) => [
      for (final item in shortlistOrder(entries, today)) item.item.id,
    ];

    test('puts the fewest days left first and leaves out the rest', () {
      final added = DateTime(2026, 12, 20, 12);
      expect(
        order([
          entry(id: 'long', ownDays: 10, added: added),
          entry(id: 'gone', ownDays: 1, added: added),
          entry(id: 'usual', added: added),
          entry(id: 'short', ownDays: 2, added: added),
          entry(id: 'reset', added: added, reset: DateTime(2026, 12, 21, 12)),
        ], Day(2026, 12, 21)),
        ['short', 'usual', 'reset', 'long'],
      );
    });

    test(
      'puts the count that started first above others with as many days',
      () {
        expect(
          order([
            entry(id: 'evening', added: DateTime(2026, 12, 20, 19)),
            entry(
              id: 'reset',
              added: DateTime(2026, 12, 19),
              reset: DateTime(2026, 12, 20, 12),
            ),
            entry(id: 'morning', added: DateTime(2026, 12, 20, 8)),
          ], Day(2026, 12, 20)),
          ['morning', 'reset', 'evening'],
        );
      },
    );

    test('is the same every time when the times are equal', () {
      final entries = [
        for (final id in ['c', 'a', 'b']) entry(id: id),
      ];
      final today = Day(2026, 12, 20);
      expect(order(entries, today), ['a', 'b', 'c']);
      expect(order(entries.reversed.toList(), today), ['a', 'b', 'c']);
    });

    test('handles nothing', () {
      expect(order([], Day(2026, 12, 20)), isEmpty);
    });
  });
}
