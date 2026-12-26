import 'day.dart';
import 'pinnable_item.dart';
import 'routine.dart';

/// Saves and loads routines.
abstract interface class RoutineDataAccess implements PinnableDataAccess {
  /// Routines that are not archived, in the order they are shown. Emits the new
  /// list after every change.
  Stream<List<Routine>> watchOpen();

  /// Archived routines, latest change first. Emits the new list after every
  /// change.
  Stream<List<Routine>> watchArchive();

  /// Adds a routine that was never done. Throws an [ArgumentError] if the title
  /// is blank.
  Future<void> add(String title);

  /// Changes the title and the day it was last done, as [lastDoneOn] describes.
  /// Throws an [ArgumentError] if the title is blank.
  Future<void> edit(String id, {required String title, required Day? lastDone});

  /// Saves the current time as when it was last done.
  Future<void> markDone(String id);

  /// Undoes [markDone] by setting the earlier time again, or none.
  Future<void> restoreLastDone(String id, DateTime? lastDone);
}
