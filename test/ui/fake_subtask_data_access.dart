import 'package:collector/domain/day.dart';
import 'package:collector/domain/item.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/subtask.dart';
import 'package:collector/domain/subtask_data_access.dart';

import 'fake_task_data_access.dart';

class FakeSubtaskDataAccess extends FakeTaskDataAccess<Subtask>
    implements SubtaskDataAccess {
  FakeSubtaskDataAccess([super.subtasks = const []]);

  @override
  Stream<ProjectSubtasks> watchProject(String projectId) => watch(() {
    final ofProject = all.where((s) => s.projectId == projectId);
    return (
      open: subtaskOrder(ofProject.where((s) => !s.archived)),
      archived: ofProject.where((s) => s.archived).toList()
        ..sort((a, b) => b.lastEditedAt.compareTo(a.lastEditedAt)),
    );
  });

  @override
  Future<void> add(
    String projectId,
    String title, {
    Priority priority = Priority.none,
    Day? dueDate,
  }) => addNew(
    (id, time) => Subtask(
      id: id,
      projectId: projectId,
      title: cleanTitle(title),
      done: false,
      dueDate: dueDate,
      priority: priority,
      archived: false,
      createdAt: time,
      lastEditedAt: time,
    ),
  );

  @override
  Subtask copy(
    Subtask old, {
    required String title,
    required Priority priority,
    required Day? dueDate,
    required bool done,
    required bool archived,
  }) => Subtask(
    id: old.id,
    projectId: old.projectId,
    title: title,
    done: done,
    dueDate: dueDate,
    priority: priority,
    archived: archived,
    createdAt: old.createdAt,
    lastEditedAt: time(),
  );
}
