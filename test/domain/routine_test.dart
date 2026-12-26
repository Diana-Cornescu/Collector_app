import 'package:collector/domain/day.dart';
import 'package:collector/domain/routine.dart';
import 'package:flutter_test/flutter_test.dart';

Routine routine({
  String id = 'a',
  String title = 'Do the laundry',
  DateTime? lastDone,
  bool pinned = false,
  bool archived = false,
  DateTime? createdAt,
}) {
  final created = createdAt ?? DateTime.utc(2026, 12, 25);
  return Routine(
    id: id,
    title: title,
    lastDone: lastDone,
    pinned: pinned,
    archived: archived,
    createdAt: created,
    lastEditedAt: created,
  );
}

void main() {
  test('routines are equal only when every field is', () {
    final done = DateTime.utc(2026, 12, 20);
    expect(routine(lastDone: done), routine(lastDone: done));
    expect(routine().hashCode, routine().hashCode);
    for (final other in [
      routine(id: 'b'),
      routine(title: 'Other'),
      routine(lastDone: done),
      routine(pinned: true),
      routine(archived: true),
      routine(createdAt: DateTime.utc(2020)),
    ]) {
      expect(other, isNot(routine()));
    }
  });

  test('pinned routines come first, both parts in routine order', () {
    DateTime at(int day) => DateTime.utc(2026, 12, day);
    final sorted = routineOrder([
      routine(id: 'never'),
      routine(id: 'pinned today', pinned: true, lastDone: at(24)),
      routine(id: 'stale', lastDone: at(1)),
      routine(id: 'pinned stale', pinned: true, lastDone: at(2)),
      routine(id: 'pinned never', pinned: true),
    ]);
    expect(
      [for (final r in sorted) r.id],
      ['pinned never', 'pinned stale', 'pinned today', 'never', 'stale'],
    );
  });

  group('routine order', () {
    List<String> order(List<Routine> routines) => [
      for (final r in routineOrder(routines)) r.id,
    ];
    DateTime at(int day, [int hour = 0]) => DateTime.utc(2026, 12, day, hour);

    test('puts the longest since last done first', () {
      expect(
        order([
          routine(id: 'recent', lastDone: at(24), createdAt: at(1)),
          routine(id: 'stalest', lastDone: at(2), createdAt: at(2)),
          routine(id: 'middle', lastDone: at(12), createdAt: at(1)),
        ]),
        ['stalest', 'middle', 'recent'],
      );
    });

    test('puts never done above the rest, the first added at the top', () {
      expect(
        order([
          routine(id: 'done', lastDone: at(1), createdAt: at(1)),
          routine(id: 'never-2', createdAt: at(9)),
          routine(id: 'never-1', createdAt: at(8)),
        ]),
        ['never-1', 'never-2', 'done'],
      );
    });

    test('puts the later of two done on the same day lower', () {
      expect(
        order([
          routine(id: 'evening', lastDone: at(20, 19)),
          routine(id: 'morning', lastDone: at(20, 8)),
        ]),
        ['morning', 'evening'],
      );
    });

    test('is the same every time when times are equal', () {
      for (final done in [null, at(20)]) {
        final routines = [
          for (final id in ['c', 'a', 'b']) routine(id: id, lastDone: done),
        ];
        expect(order(routines), ['a', 'b', 'c']);
        expect(order(routines.reversed.toList()), ['a', 'b', 'c']);
      }
    });

    test('handles no routines', () => expect(order([]), isEmpty));
  });

  group('days since last done', () {
    /// [done] is the time shown on the phone's clock.
    int? days(DateTime done, Day today) =>
        routine(lastDone: done.toUtc()).daysSinceDone(today);

    test('is null when never done', () {
      expect(routine().daysSinceDone(Day(2026, 12, 25)), isNull);
    });

    test('counts calendar days, not 24-hour periods', () {
      final lateEvening = DateTime(2026, 12, 24, 23, 59);
      expect(days(lateEvening, Day(2026, 12, 24)), 0);
      expect(days(lateEvening, Day(2026, 12, 25)), 1);
      expect(days(DateTime(2026, 12, 24), Day(2026, 12, 24)), 0);
      expect(days(DateTime(2026, 12, 24), Day(2026, 12, 25)), 1);
    });

    test('counts across months, years and 29 February', () {
      expect(days(DateTime(2026, 11, 30, 12), Day(2026, 12, 2)), 2);
      expect(days(DateTime(2026, 12, 31, 12), Day(2027, 1, 1)), 1);
      expect(days(DateTime(2028, 2, 28, 12), Day(2028, 3, 1)), 2);
      expect(days(DateTime(2025, 12, 25, 12), Day(2026, 12, 25)), 365);
    });

    test('counts a time in the future as today', () {
      expect(days(DateTime(2026, 12, 28, 12), Day(2026, 12, 25)), 0);
    });
  });

  group('changing the day it was last done', () {
    final now = DateTime(2026, 12, 25, 9, 30).toUtc();
    final evening = DateTime(2026, 12, 20, 21, 15).toUtc();

    test('keeps the exact time when the day is the same', () {
      expect(lastDoneOn(Day(2026, 12, 20), before: evening, now: now), evening);
      final early = DateTime(2026, 12, 25, 1).toUtc();
      expect(lastDoneOn(Day(2026, 12, 25), before: early, now: now), early);
    });

    test('uses the current time for today', () {
      for (final before in [null, evening]) {
        expect(lastDoneOn(Day(2026, 12, 25), before: before, now: now), now);
      }
    });

    test('uses noon for any other day', () {
      final noon = DateTime(2026, 12, 19, 12).toUtc();
      for (final before in [null, evening]) {
        final done = lastDoneOn(Day(2026, 12, 19), before: before, now: now);
        expect(done, noon);
        expect(done!.isUtc, isTrue);
      }
    });

    test('is empty without a day', () {
      expect(lastDoneOn(null, before: evening, now: now), isNull);
    });
  });

  // A day has 23 or 25 hours when the clocks change. These cover the dates in
  // North America and Europe; they only bite in a time zone that has them.
  test('days since last done are right when the clocks change', () {
    for (final (month, day) in [(3, 14), (3, 28), (10, 31), (11, 7)]) {
      final changed = Day(2027, month, day);
      final next = Day.of(DateTime.utc(2027, month, day + 1));
      for (final hour in [0, 12, 23]) {
        final before = routine(
          lastDone: DateTime(2027, month, day - 1, hour, 30).toUtc(),
        );
        expect(before.daysSinceDone(changed), 1);
        expect(before.daysSinceDone(next), 2);
      }
    }
  });
}
