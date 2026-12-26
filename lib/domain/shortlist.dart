import 'dart:math';

import 'day.dart';
import 'item.dart';
import 'routine.dart';
import 'strategy.dart';
import 'subtask.dart';
import 'todo.dart';

/// The types that can be on the shortlist: the ones that can be acted on. A
/// whole goal or project cannot.
enum ShortlistType {
  todo,
  strategy,
  subtask,
  routine;

  /// Throws an [ArgumentError] if [item] is of a type that cannot be on it.
  static ShortlistType of(Item item) => switch (item) {
    Todo() => todo,
    Strategy() => strategy,
    Subtask() => subtask,
    Routine() => routine,
    _ => throw ArgumentError.value(item, 'item', 'cannot be shortlisted'),
  };
}

/// How many days an item stays on the shortlist, until the user changes it.
const defaultDecayDays = 3;

/// The numbers of days the user can choose from.
const lowestDecayDays = 1;
const highestDecayDays = 30;

/// Whether [days] is a number the user can choose.
bool isValidDecayDays(int days) =>
    days >= lowestDecayDays && days <= highestDecayDays;

/// How fast an item decays compared with the setting. More days is less decay.
enum Decay { less, usual, more }

/// One item that was put on the shortlist, and how long it stays there.
class ShortlistEntry {
  const ShortlistEntry({
    required this.item,
    this.parentTitle,
    required this.ownDays,
    required this.defaultDays,
    required this.addedAt,
    required this.resetAt,
  });

  final Item item;

  /// The title of the goal or project the item belongs to, if it is a strategy
  /// or subtask.
  final String? parentTitle;

  /// The item's own number of days, or null if it follows the setting.
  final int? ownDays;

  /// The setting.
  final int defaultDays;

  /// In UTC, like [resetAt].
  final DateTime addedAt;

  /// Null until the decay is reset, which can be done once.
  final DateTime? resetAt;

  ShortlistType get type => ShortlistType.of(item);

  /// Whether this is the entry of [other], perhaps with older details.
  bool isOf(Item other) =>
      item.id == other.id && type == ShortlistType.of(other);

  bool get wasReset => resetAt != null;

  /// When the count started.
  DateTime get countsFrom => resetAt ?? addedAt;

  /// The full number of days.
  int get days => ownDays ?? defaultDays;

  Decay get decay => switch (days.compareTo(defaultDays)) {
    > 0 => Decay.less,
    < 0 => Decay.more,
    _ => Decay.usual,
  };

  /// How many days are left, counting [today]. On the first day it is the full
  /// number, and at 0 the item has dropped off.
  int daysLeft(Day today) => max(0, days - daysAgo(countsFrom, today));

  /// The part of the item's own days that is left, from 1 down to 0.
  double fullness(Day today) => daysLeft(today) / days;

  bool isListed(Day today) => daysLeft(today) > 0;

  Object get _fields =>
      (item, parentTitle, ownDays, defaultDays, addedAt, resetAt);

  @override
  bool operator ==(Object other) =>
      other is ShortlistEntry && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

/// The [entries] that still have days left, the fewest first. Those with as many
/// are in the order their counts started.
List<ShortlistEntry> shortlistOrder(
  Iterable<ShortlistEntry> entries,
  Day today,
) =>
    [
      for (final entry in entries)
        if (entry.isListed(today)) entry,
    ]..sort((a, b) {
      final byDays = a.daysLeft(today).compareTo(b.daysLeft(today));
      if (byDays != 0) return byDays;
      final byStart = a.countsFrom.compareTo(b.countsFrom);
      // Keeps the order steady when the times are equal.
      return byStart != 0 ? byStart : a.item.id.compareTo(b.item.id);
    });
