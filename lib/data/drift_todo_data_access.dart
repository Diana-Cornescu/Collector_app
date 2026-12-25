import 'package:drift/drift.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import '../domain/todo.dart';
import '../domain/todo_data_access.dart';
import 'app_database.dart';
import 'drift_item_data_access.dart';
import 'tables.dart';

class DriftTodoDataAccess extends DriftItemDataAccess<Todos, TodoRow, Todo>
    implements TodoDataAccess {
  DriftTodoDataAccess(AppDatabase db, {super.now, super.newId})
    : super(db, db.todos);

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
  Future<void> edit(
    String id, {
    required String title,
    required Priority priority,
    required Day? dueDate,
  }) async => change(
    id,
    TodosCompanion(
      title: Value(checkedTitle(title)),
      priority: Value(priority),
      dueDate: Value(dueDate),
    ),
  );

  @override
  Future<void> tick(String id) => change(
    id,
    const TodosCompanion(done: Value(true), archived: Value(true)),
  );

  @override
  Future<void> putBack(String id) => change(
    id,
    const TodosCompanion(done: Value(false), archived: Value(false)),
  );

  @override
  Todo toItem(TypedResult result) {
    final row = result.readTable(table);
    return Todo(
      id: row.id,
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
