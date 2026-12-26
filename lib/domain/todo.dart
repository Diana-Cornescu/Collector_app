import 'item.dart';
import 'task.dart';

/// A one-off task that belongs to nothing else.
class Todo extends Task {
  const Todo({
    required super.id,
    required super.title,
    required super.done,
    required super.dueDate,
    required super.priority,
    required super.archived,
    required super.createdAt,
    required super.lastEditedAt,
  });

  @override
  Object get fields =>
      (id, title, done, dueDate, priority, archived, createdAt, lastEditedAt);
}

/// [todos] in the order the inbox shows them: most flags first, then newest
/// first.
List<Todo> inboxOrder(Iterable<Todo> todos) => [...todos]..sort(compareFlagged);
