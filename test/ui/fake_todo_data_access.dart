import 'dart:async';

import 'package:collector/domain/day.dart';
import 'package:collector/domain/draft_capture.dart';
import 'package:collector/domain/item.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/todo.dart';
import 'package:collector/domain/todo_data_access.dart';

/// Keeps to-dos in memory, so screen tests need no database.
class FakeTodoDataAccess implements TodoDataAccess {
  FakeTodoDataAccess([List<Todo> todos = const []])
    : _todos = {for (final todo in todos) todo.id: todo};

  final Map<String, Todo> _todos;
  final _changes = StreamController<void>.broadcast(sync: true);
  var _edits = 0;

  /// While true, every change fails and nothing is saved.
  bool failing = false;

  /// When set, adding waits for this, to act out slow storage.
  Completer<void>? addWaitsFor;

  Iterable<Todo> get all => _todos.values;

  Todo? operator [](String id) => _todos[id];

  Stream<List<Todo>> _watch(List<Todo> Function() list) =>
      Stream.multi((listener) {
        listener.add(list());
        final changes = _changes.stream.listen((_) => listener.add(list()));
        listener.onCancel = changes.cancel;
      });

  @override
  Stream<List<Todo>> watchInbox() =>
      _watch(() => inboxOrder(_todos.values.where((t) => !t.archived)));

  @override
  Stream<List<Todo>> watchArchive() => _watch(
    () =>
        _todos.values.where((t) => t.archived).toList()
          ..sort((a, b) => b.lastEditedAt.compareTo(a.lastEditedAt)),
  );

  @override
  Future<void> add(DraftCapture draft) async {
    await addWaitsFor?.future;
    _save(
      Todo(
        id: 'new-${_todos.length}',
        title: cleanTitle(draft.title),
        done: false,
        dueDate: draft.dueDate,
        priority: draft.priority,
        archived: false,
        createdAt: _time(),
        lastEditedAt: _time(),
      ),
    );
  }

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

  @override
  Future<void> delete(String id) async {
    _failIfAsked();
    _todos.remove(id);
    _changes.add(null);
  }

  Future<void> _change(String id, Map<String, Object?> change) async => _save(
    Todo.fromJson({
      ..._todos[id]!.toJson(),
      ...change,
      'last_edited_at': _time().toIso8601String(),
    }),
  );

  void _save(Todo todo) {
    _failIfAsked();
    _todos[todo.id] = todo;
    _changes.add(null);
  }

  void _failIfAsked() {
    if (failing) throw StateError('storage unavailable');
  }

  /// Later than every time used in the tests, and later each time.
  DateTime _time() => DateTime.utc(2030).add(Duration(seconds: _edits++));
}
