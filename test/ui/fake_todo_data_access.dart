import 'package:collector/domain/day.dart';
import 'package:collector/domain/item.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/todo.dart';
import 'package:collector/domain/todo_data_access.dart';

import 'fake_task_data_access.dart';

class FakeTodoDataAccess extends FakeTaskDataAccess<Todo>
    implements TodoDataAccess {
  FakeTodoDataAccess([super.todos = const []]);

  @override
  Stream<List<Todo>> watchInbox() =>
      watch(() => inboxOrder(all.where((t) => !t.archived)));

  @override
  Future<void> add(
    String title, {
    Priority priority = Priority.none,
    Day? dueDate,
  }) => addNew(
    (id, time) => Todo(
      id: id,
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
  Todo copy(
    Todo old, {
    required String title,
    required Priority priority,
    required Day? dueDate,
    required bool done,
    required bool archived,
  }) => Todo(
    id: old.id,
    title: title,
    done: done,
    dueDate: dueDate,
    priority: priority,
    archived: archived,
    createdAt: old.createdAt,
    lastEditedAt: time(),
  );
}
