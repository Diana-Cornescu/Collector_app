import 'day.dart';
import 'snoozable_item.dart';

/// A long-term aim. Its strategies, projects and notes are saved separately; the
/// counts and [nextCheckIn] are worked out from them.
class Goal extends SnoozableItem {
  const Goal({
    required super.id,
    required super.title,
    required super.snooze,
    required super.pinned,
    required super.archived,
    required super.createdAt,
    required super.lastEditedAt,
    required this.openStrategies,
    required this.archivedStrategies,
    required this.nextCheckIn,
    required this.linkedProjects,
    this.linkedNotes = 0,
  });

  /// How many strategies are not archived.
  final int openStrategies;
  final int archivedStrategies;

  /// The earliest check-in date of the open strategies.
  final Day? nextCheckIn;

  /// How many projects serve this goal, archived ones included.
  final int linkedProjects;

  /// How many notes are linked to this goal, archived ones included.
  final int linkedNotes;

  /// Whether to point out a check-in. Never for a snoozed goal.
  bool isCheckInDue(Day today) => !snooze && hasArrived(nextCheckIn, today);

  @override
  Object get fields => (
    id,
    title,
    snooze,
    pinned,
    archived,
    createdAt,
    lastEditedAt,
    openStrategies,
    archivedStrategies,
    nextCheckIn,
    linkedProjects,
    linkedNotes,
  );
}
