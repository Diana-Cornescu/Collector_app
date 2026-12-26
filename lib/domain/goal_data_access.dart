import 'goal.dart';
import 'pinnable_item.dart';

/// Saves and loads goals.
abstract interface class GoalDataAccess implements PinnableDataAccess {
  /// Goals that are not archived, in no particular order. Emits the new list
  /// after every change to a goal, its strategies or its projects.
  Stream<List<Goal>> watchOpen();

  /// Archived goals, latest change first.
  Stream<List<Goal>> watchArchive();

  /// One goal, or null once it no longer exists.
  Stream<Goal?> watchOne(String id);

  /// Adds an active goal. Throws an [ArgumentError] if the title is blank.
  Future<void> add(String title);

  /// Throws an [ArgumentError] if the title is blank.
  Future<void> edit(String id, {required String title, required bool snooze});

  /// Removes a goal and all its strategies for good. Its projects stay, without
  /// a goal. Does nothing if it is already gone.
  @override
  Future<void> delete(String id);
}
