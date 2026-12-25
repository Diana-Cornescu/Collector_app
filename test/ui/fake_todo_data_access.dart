import 'package:collector/domain/day.dart';
import 'package:collector/domain/draft_capture.dart';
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
  Future<void> add(DraftCapture draft) => addNew(
    (id, time) => Todo(
      id: id,
      title: cleanTitle(draft.title),
      done: false,
      dueDate: draft.dueDate,
      priority: draft.priority,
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
  }) => _change(id, {
    'title': cleanTitle(title),
    'priority': priority.flags,
    'due_date': dueDate?.toString(),
  });

  @override
  Future<void> tick(String id) => _change(id, {'done': true, 'archived': true});

  @override
  Future<void> archive(String id) => _change(id, {'archived': true});

  @override
  Future<void> putBack(String id) =>
      _change(id, {'done': false, 'archived': false});

  Future<void> _change(String id, Map<String, Object?> change) async => save(
    Todo.fromJson({
      ...this[id]!.toJson(),
      ...change,
      'last_edited_at': time().toIso8601String(),
    }),
  );
}
