import 'day.dart';
import 'item.dart';
import 'priority.dart';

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

  factory Todo.fromJson(Map<String, Object?> json) => Todo(
    id: json['id'] as String,
    title: json['title'] as String,
    done: json['done'] as bool,
    dueDate: switch (json['due_date']) {
      null => null,
      final date => Day.parse(date as String),
    },
    priority: Priority.fromFlags(json['priority'] as int),
    archived: json['archived'] as bool,
    createdAt: DateTime.parse(json['created_at'] as String).toUtc(),
    lastEditedAt: DateTime.parse(json['last_edited_at'] as String).toUtc(),
  );

  final bool done;
  final Day? dueDate;

  /// Whether the due date is before [today]. Due today is not overdue.
  bool isOverdue(Day today) => (dueDate?.compareTo(today) ?? 0) < 0;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'done': done,
    'due_date': dueDate?.toString(),
    'priority': priority.flags,
    'archived': archived,
    'created_at': createdAt.toUtc().toIso8601String(),
    'last_edited_at': lastEditedAt.toUtc().toIso8601String(),
  };

  @override
  Object get fields =>
      (id, title, done, dueDate, priority, archived, createdAt, lastEditedAt);

  @override
  String toString() => 'Todo${toJson()}';
}

/// [todos] in the order the inbox shows them: most flags first, then newest
/// first.
List<Todo> inboxOrder(Iterable<Todo> todos) => [...todos]..sort(compareFlagged);
