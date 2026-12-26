import 'package:drift/drift.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import '../domain/shortlist.dart';
import '../domain/todo.dart';
import '../domain/todo_data_access.dart';
import 'app_database.dart';
import 'drift_pinnable_data_access.dart';
import 'drift_task_data_access.dart';
import 'tables.dart';

class DriftTodoDataAccess extends DriftTaskDataAccess<Todos, TodoRow, Todo>
    with DriftPinnableDataAccess
    implements TodoDataAccess {
  DriftTodoDataAccess(AppDatabase db, {super.now, super.newId})
    : super(db, db.todos);

  @override
  ShortlistType get shortlistType => ShortlistType.todo;

  @override
  Stream<List<Todo>> watchInbox() => watchOpen().map(inboxOrder);

  @override
  Future<void> add(
    String title, {
    Priority priority = Priority.none,
    Day? dueDate,
  }) async {
    final checked = checkedTitle(title);
    await insert(
      (id, time) => TodosCompanion.insert(
        id: id,
        title: checked,
        priority: Value(priority),
        dueDate: Value(dueDate),
        createdAt: time,
        lastEditedAt: time,
      ),
    );
  }

  @override
  Todo toItem(TypedResult result) {
    final row = result.readTable(table);
    return Todo(
      id: row.id,
      title: row.title,
      done: row.done,
      dueDate: row.dueDate,
      priority: row.priority,
      pinned: row.pinned,
      archived: row.archived,
      createdAt: row.createdAt,
      lastEditedAt: row.lastEditedAt,
    );
  }
}
