import 'package:collector/domain/day.dart';
import 'package:collector/domain/item.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/todo.dart';
import 'package:collector/domain/todo_data_access.dart';

import 'fake_item_data_access.dart';

class FakeTodoDataAccess extends FakeItemDataAccess<Todo>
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
  Future<void> edit(
    String id, {
    required String title,
    required Priority priority,
    required Day? dueDate,
  }) async => _save(
    this[id]!,
    title: cleanTitle(title),
    priority: priority,
    dueDate: dueDate,
  );

  @override
  Future<void> tick(String id) => _move(id, done: true, archived: true);

  @override
  Future<void> archive(String id) => _move(id, archived: true);

  @override
  Future<void> putBack(String id) => _move(id, done: false, archived: false);

  Future<void> _move(String id, {bool? done, required bool archived}) async {
    final old = this[id]!;
    _save(
      old,
      title: old.title,
      priority: old.priority,
      dueDate: old.dueDate,
      done: done,
      archived: archived,
    );
  }

  void _save(
    Todo old, {
    required String title,
    required Priority priority,
    required Day? dueDate,
    bool? done,
    bool? archived,
  }) => save(
    Todo(
      id: old.id,
      title: title,
      done: done ?? old.done,
      dueDate: dueDate,
      priority: priority,
      archived: archived ?? old.archived,
      createdAt: old.createdAt,
      lastEditedAt: time(),
    ),
  );
}
