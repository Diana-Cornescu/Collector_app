import 'day.dart';
import 'pinnable_item.dart';
import 'project.dart';

/// Saves and loads projects.
abstract interface class ProjectDataAccess implements PinnableDataAccess {
  /// Projects that are not archived, in no particular order. Emits the new list
  /// after every change to a project, its subtasks or its goal.
  Stream<List<Project>> watchOpen();

  /// Archived projects, latest change first.
  Stream<List<Project>> watchArchive();

  /// The projects of one goal that are not archived, in no particular order.
  Stream<List<Project>> watchGoal(String goalId);

  /// One project, or null once it no longer exists.
  Stream<Project?> watchOne(String id);

  /// Adds an active project. Throws an [ArgumentError] if the title is blank.
  Future<void> add(String title);

  /// Throws an [ArgumentError] if the title is blank.
  Future<void> edit(
    String id, {
    required String title,
    required String? goalId,
    required Day? endDate,
    required bool snooze,
  });

  /// Removes a project and all its subtasks for good. Does nothing if it is
  /// already gone.
  @override
  Future<void> delete(String id);
}
