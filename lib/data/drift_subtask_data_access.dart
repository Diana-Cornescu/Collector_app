import 'package:drift/drift.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import '../domain/shortlist.dart';
import '../domain/subtask.dart';
import '../domain/subtask_data_access.dart';
import 'app_database.dart';
import 'drift_task_data_access.dart';
import 'tables.dart';

class DriftSubtaskDataAccess
    extends DriftTaskDataAccess<Subtasks, SubtaskRow, Subtask>
    implements SubtaskDataAccess {
  DriftSubtaskDataAccess(AppDatabase db, {super.now, super.newId})
    : super(db, db.subtasks);

  @override
  ShortlistType get shortlistType => ShortlistType.subtask;

  @override
  Stream<ProjectSubtasks> watchProject(String projectId) =>
      watchChildren((t) => t.projectId.equals(projectId), subtaskOrder);

  @override
  Future<void> add(
    String projectId,
    String title, {
    Priority priority = Priority.none,
    Day? dueDate,
  }) async {
    final checked = checkedTitle(title);
    await insert(
      (id, time) => SubtasksCompanion.insert(
        id: id,
        projectId: projectId,
        title: checked,
        priority: Value(priority),
        dueDate: Value(dueDate),
        createdAt: time,
        lastEditedAt: time,
      ),
    );
  }

  @override
  Subtask toItem(TypedResult result) {
    final row = result.readTable(table);
    return Subtask(
      id: row.id,
      projectId: row.projectId,
      title: row.title,
      done: row.done,
      dueDate: row.dueDate,
      priority: row.priority,
      archived: row.archived,
      createdAt: row.createdAt,
      lastEditedAt: row.lastEditedAt,
    );
  }
}
