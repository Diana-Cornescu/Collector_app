import 'day.dart';
import 'draft_capture.dart';
import 'item.dart';
import 'priority.dart';
import 'todo.dart';

/// Saves and loads to-dos.
abstract interface class TodoDataAccess implements ItemDataAccess {
  /// Open to-dos in inbox order. Emits the new list after every change.
  Stream<List<Todo>> watchInbox();

  /// Archived to-dos, latest change first. Emits the new list after every
  /// change.
  Stream<List<Todo>> watchArchive();

  /// Saves [draft] as a new to-do and clears the saved draft. Either both
  /// happen or neither does. Throws an [ArgumentError] if the title is blank.
  Future<void> add(DraftCapture draft);

  /// Throws an [ArgumentError] if the title is blank.
  Future<void> edit(
    String id, {
    required String title,
    required Priority priority,
    required Day? dueDate,
  });

  /// Marks a to-do as done, which archives it.
  Future<void> tick(String id);

  /// Archives a to-do without marking it as done.
  @override
  Future<void> archive(String id);

  /// Returns an archived to-do to the inbox as open. Also undoes [tick].
  @override
  Future<void> putBack(String id);
}
