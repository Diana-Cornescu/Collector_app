import 'dart:math';

import 'day.dart';
import 'item.dart';
import 'pinnable_item.dart';

/// Something to do again and again, with no schedule. Doing it only updates
/// [lastDone]; it is never finished.
class Routine extends Item implements PinnableItem {
  const Routine({
    required super.id,
    required super.title,
    required this.lastDone,
    required this.pinned,
    required super.archived,
    required super.createdAt,
    required super.lastEditedAt,
  });

  /// In UTC. Null until it is first done.
  final DateTime? lastDone;

  @override
  final bool pinned;

  /// How many calendar days before [today] this was last done, or null if it
  /// never was. A time in the future, left by a change of the phone's clock,
  /// counts as today.
  int? daysSinceDone(Day today) => switch (lastDone) {
    null => null,
    final time => max(0, today.daysSince(Day.of(time.toLocal()))),
  };

  @override
  Object get fields =>
      (id, title, lastDone, pinned, archived, createdAt, lastEditedAt);
}

/// [routines] in the order they are shown: pinned ones first, then never done,
/// in the order they were added, then the longest since last done.
List<Routine> routineOrder(Iterable<Routine> routines) => pinnedFirst(
  [...routines]..sort((a, b) {
    final order = switch ((a.lastDone, b.lastDone)) {
      (null, null) => a.createdAt.compareTo(b.createdAt),
      (null, _) => -1,
      (_, null) => 1,
      (final a?, final b?) => a.compareTo(b),
    };
    // Keeps the order steady when the times are equal.
    return order != 0 ? order : a.id.compareTo(b.id);
  }),
);

/// The time to save when the day a routine was last done is changed to [day].
/// The exact time [before] is kept if the day is the same. Otherwise it is [now]
/// for today, and noon for any other day.
DateTime? lastDoneOn(
  Day? day, {
  required DateTime? before,
  required DateTime now,
}) {
  if (day == null) return null;
  for (final time in [?before, now]) {
    if (Day.of(time.toLocal()) == day) return time;
  }
  return DateTime(day.year, day.month, day.day, 12).toUtc();
}
