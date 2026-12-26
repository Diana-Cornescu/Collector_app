import 'day.dart';
import 'priority.dart';
import 'subtask.dart';
import 'task.dart';

/// A project's subtasks: the open ones in the order they are shown, and the
/// archived ones with the latest change first.
typedef ProjectSubtasks = ({List<Subtask> open, List<Subtask> archived});

/// Saves and loads subtasks.
abstract interface class SubtaskDataAccess implements TaskDataAccess {
  /// The subtasks of one project. Emits them again after every change.
  Stream<ProjectSubtasks> watchProject(String projectId);

  /// Throws an [ArgumentError] if the title is blank.
  Future<void> add(
    String projectId,
    String title, {
    Priority priority = Priority.none,
    Day? dueDate,
  });
}
