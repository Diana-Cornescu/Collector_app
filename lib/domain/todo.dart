import 'item.dart';
import 'pinnable_item.dart';
import 'task.dart';

/// A one-off task that belongs to nothing else.
class Todo extends Task implements PinnableItem {
  const Todo({
    required super.id,
    required super.title,
    required super.done,
    required super.dueDate,
    required super.priority,
    required this.pinned,
    required super.archived,
    required super.createdAt,
    required super.lastEditedAt,
  });

  @override
  final bool pinned;

  @override
  Object get fields => (
    id,
    title,
    done,
    dueDate,
    priority,
    pinned,
    archived,
    createdAt,
    lastEditedAt,
  );
}

/// [todos] in the order the inbox shows them: pinned ones first, then most
/// flags first, then newest first.
List<Todo> inboxOrder(Iterable<Todo> todos) =>
    pinnedFirst([...todos]..sort(compareFlagged));
