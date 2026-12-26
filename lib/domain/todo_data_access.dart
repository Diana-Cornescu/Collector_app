import 'day.dart';
import 'pinnable_item.dart';
import 'priority.dart';
import 'task.dart';
import 'todo.dart';

/// Saves and loads to-dos.
abstract interface class TodoDataAccess
    implements TaskDataAccess, PinnableDataAccess {
  /// Open to-dos in inbox order. Emits the new list after every change.
  Stream<List<Todo>> watchInbox();

  /// Archived to-dos, latest change first. Emits the new list after every
  /// change.
  Stream<List<Todo>> watchArchive();

  /// Throws an [ArgumentError] if the title is blank.
  Future<void> add(
    String title, {
    Priority priority = Priority.none,
    Day? dueDate,
  });
}
