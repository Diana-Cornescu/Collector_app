import 'item.dart';
import 'task.dart';

/// One step of a project.
class Subtask extends Task {
  const Subtask({
    required super.id,
    required this.projectId,
    required super.title,
    required super.done,
    required super.dueDate,
    required super.priority,
    required super.archived,
    required super.createdAt,
    required super.lastEditedAt,
  });

  final String projectId;

  @override
  Object get fields => (
    id,
    projectId,
    title,
    done,
    dueDate,
    priority,
    archived,
    createdAt,
    lastEditedAt,
  );
}

/// [subtasks] in the order they are shown: most flags first, then in the order
/// they were added, because steps are usually written first to last.
List<Subtask> subtaskOrder(Iterable<Subtask> subtasks) =>
    [...subtasks]..sort((a, b) => compareFlagged(a, b, newestFirst: false));
