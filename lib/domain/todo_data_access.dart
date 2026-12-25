import 'day.dart';
import 'draft_capture.dart';
import 'priority.dart';
import 'todo.dart';

/// Saves and loads to-dos. Every change also updates the to-do's edit time.
///
/// Changing a to-do that no longer exists throws a [StateError].
abstract interface class TodoDataAccess {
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
  Future<void> archive(String id);

  /// Returns an archived to-do to the inbox as open. Also undoes [tick].
  Future<void> putBack(String id);

  /// Removes a to-do for good. Does nothing if it is already gone.
  Future<void> delete(String id);
}
