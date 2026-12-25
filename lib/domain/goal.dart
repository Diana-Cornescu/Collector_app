import 'day.dart';
import 'item.dart';

/// A long-term aim. Its strategies are saved separately; the counts and
/// [nextCheckIn] are worked out from them.
class Goal extends Item {
  const Goal({
    required super.id,
    required super.title,
    required this.snooze,
    required super.archived,
    required super.createdAt,
    required super.lastEditedAt,
    required this.openStrategies,
    required this.archivedStrategies,
    required this.nextCheckIn,
  });

  /// On hold. A goal is active when this is false.
  final bool snooze;

  /// How many strategies are not archived.
  final int openStrategies;
  final int archivedStrategies;

  /// The earliest check-in date of the open strategies.
  final Day? nextCheckIn;

  /// Whether to point out a check-in. Never for a snoozed goal.
  bool isCheckInDue(Day today) => !snooze && hasArrived(nextCheckIn, today);

  @override
  Object get fields => (
    id,
    title,
    snooze,
    archived,
    createdAt,
    lastEditedAt,
    openStrategies,
    archivedStrategies,
    nextCheckIn,
  );
}

/// [goals] in the order they are shown: alphabetical whatever the capital
/// letters, with the snoozed ones apart.
({List<Goal> active, List<Goal> snoozed}) goalOrder(Iterable<Goal> goals) {
  final sorted = [...goals]
    ..sort((a, b) {
      final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
      // Keeps the order steady when two have the same title.
      return byTitle != 0 ? byTitle : a.id.compareTo(b.id);
    });
  return (
    active: [
      for (final goal in sorted)
        if (!goal.snooze) goal,
    ],
    snoozed: [
      for (final goal in sorted)
        if (goal.snooze) goal,
    ],
  );
}
