import 'dart:math';

/// A calendar date with no time or time zone, so it cannot shift when either
/// changes.
class Day implements Comparable<Day> {
  /// Throws an [ArgumentError] if there is no such date.
  Day(int year, int month, int day) : _date = DateTime.utc(year, month, day) {
    if (_date.year != year || _date.month != month || _date.day != day) {
      throw ArgumentError('No such date: $year-$month-$day');
    }
  }

  /// The date shown by [time], in whichever time zone [time] is in.
  Day.of(DateTime time) : this(time.year, time.month, time.day);

  /// Reads `YYYY-MM-DD`. Throws a [FormatException] for anything else.
  factory Day.parse(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) throw FormatException('Not a YYYY-MM-DD date', text);
    try {
      return Day(
        int.parse(match[1]!),
        int.parse(match[2]!),
        int.parse(match[3]!),
      );
    } on ArgumentError {
      throw FormatException('No such date', text);
    }
  }

  static final _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final DateTime _date;

  int get year => _date.year;
  int get month => _date.month;
  int get day => _date.day;

  /// How many days this is after [other]. Negative if it is before.
  int daysSince(Day other) => _date.difference(other._date).inDays;

  @override
  int compareTo(Day other) => _date.compareTo(other._date);

  @override
  bool operator ==(Object other) => other is Day && other._date == _date;

  @override
  int get hashCode => _date.hashCode;

  /// The date as `YYYY-MM-DD`.
  @override
  String toString() => _date.toIso8601String().substring(0, 10);
}

/// How many calendar days before [today] the [time] was, in the phone's time
/// zone. A time in the future, left by a change of the phone's clock, counts as
/// today.
int daysAgo(DateTime time, Day today) =>
    max(0, today.daysSince(Day.of(time.toLocal())));

/// Whether [day] is [today] or earlier. False when there is no day.
bool hasArrived(Day? day, Day today) =>
    day != null && day.compareTo(today) <= 0;

/// Whether [day] is before [today]. False when there is no day.
bool hasPassed(Day? day, Day today) => day != null && day.compareTo(today) < 0;

/// The current date in the phone's time zone.
Day currentDay() => Day.of(DateTime.now());
