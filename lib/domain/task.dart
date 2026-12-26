import 'day.dart';
import 'item.dart';
import 'priority.dart';

/// An item that can be ticked off, which archives it.
abstract class Task extends FlaggedItem {
  const Task({
    required super.id,
    required super.title,
    required this.done,
    required this.dueDate,
    required super.priority,
    required super.archived,
    required super.createdAt,
    required super.lastEditedAt,
  });

  final bool done;
  final Day? dueDate;

  /// Whether the due date is before [today]. Due today is not overdue, and
  /// neither is an archived task.
  bool isOverdue(Day today) => !archived && hasPassed(dueDate, today);
}

/// The changes that work the same for every type of task.
abstract interface class TaskDataAccess implements ItemDataAccess {
  /// Throws an [ArgumentError] if the title is blank.
  Future<void> edit(
    String id, {
    required String title,
    required Priority priority,
    required Day? dueDate,
  });

  /// Marks a task as done, which archives it.
  Future<void> tick(String id);

  /// Archives a task without marking it as done.
  @override
  Future<void> archive(String id);

  /// Takes a task out of the archive as open. Also undoes [tick].
  @override
  Future<void> putBack(String id, {bool undo = false});
}
