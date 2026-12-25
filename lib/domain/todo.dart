import 'day.dart';
import 'item.dart';

/// A one-off item. Ticking it off archives it.
class Todo extends FlaggedItem {
  const Todo({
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

  /// Whether the due date is before [today]. Due today is not overdue.
  bool isOverdue(Day today) => (dueDate?.compareTo(today) ?? 0) < 0;

  @override
  Object get fields =>
      (id, title, done, dueDate, priority, archived, createdAt, lastEditedAt);
}

/// [todos] in the order the inbox shows them: most flags first, then newest
/// first.
List<Todo> inboxOrder(Iterable<Todo> todos) => [...todos]..sort(compareFlagged);
