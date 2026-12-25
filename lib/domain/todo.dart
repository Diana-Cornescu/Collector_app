import 'day.dart';
import 'priority.dart';

/// A one-off item. Ticking it off archives it.
class Todo {
  const Todo({
    required this.id,
    required this.title,
    required this.done,
    required this.dueDate,
    required this.priority,
    required this.archived,
    required this.createdAt,
    required this.lastEditedAt,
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

  final String id;
  final String title;
  final bool done;
  final Day? dueDate;
  final Priority priority;
  final bool archived;

  /// In UTC, like [lastEditedAt].
  final DateTime createdAt;
  final DateTime lastEditedAt;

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

  Object get _fields =>
      (id, title, done, dueDate, priority, archived, createdAt, lastEditedAt);

  @override
  bool operator ==(Object other) => other is Todo && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;

  @override
  String toString() => 'Todo${toJson()}';
}

final _lineBreaks = RegExp(r'[\r\n]+');

/// [text] as a one-line title: line breaks become spaces, and spaces at both
/// ends are removed. An empty result must not be saved.
String cleanTitle(String text) => text.trim().replaceAll(_lineBreaks, ' ');

/// [todos] in the order the inbox shows them: most flags first, then newest
/// first.
List<Todo> inboxOrder(Iterable<Todo> todos) => [...todos]
  ..sort((a, b) {
    final byPriority = b.priority.flags.compareTo(a.priority.flags);
    if (byPriority != 0) return byPriority;
    final byAge = b.createdAt.compareTo(a.createdAt);
    // Keeps the order steady when two were created at the same moment.
    return byAge != 0 ? byAge : a.id.compareTo(b.id);
  });
