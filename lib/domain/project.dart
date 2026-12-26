import 'day.dart';
import 'snoozable_item.dart';

/// The goal a project serves.
typedef LinkedGoal = ({String id, String title, bool archived});

/// Something to finish in several steps. Its subtasks are saved separately; the
/// counts and [nextDueDate] are worked out from them.
class Project extends SnoozableItem {
  const Project({
    required super.id,
    required super.title,
    required this.goal,
    required this.endDate,
    required super.snooze,
    required super.pinned,
    required super.archived,
    required super.createdAt,
    required super.lastEditedAt,
    required this.openSubtasks,
    required this.archivedSubtasks,
    required this.nextDueDate,
  });

  final LinkedGoal? goal;
  final Day? endDate;

  /// How many subtasks are not archived.
  final int openSubtasks;
  final int archivedSubtasks;

  /// The earliest due date of the open subtasks.
  final Day? nextDueDate;

  /// Whether to point out that the end date is over. Never for a snoozed
  /// project.
  bool isPastEnd(Day today) => !snooze && hasPassed(endDate, today);

  /// Whether to point out an overdue subtask. Never for a snoozed project.
  bool hasOverdueSubtask(Day today) => !snooze && hasPassed(nextDueDate, today);

  @override
  Object get fields => (
    id,
    title,
    goal,
    endDate,
    snooze,
    pinned,
    archived,
    createdAt,
    lastEditedAt,
    openSubtasks,
    archivedSubtasks,
    nextDueDate,
  );
}
