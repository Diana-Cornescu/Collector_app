import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/day.dart';
import '../domain/draft_capture.dart';
import '../domain/priority.dart';
import '../domain/todo.dart';
import '../domain/todo_data_access.dart';
import 'app_database.dart';

class DriftTodoDataAccess implements TodoDataAccess {
  /// Tests can pass their own clock and ids.
  DriftTodoDataAccess(
    this._db, {
    this._now = DateTime.now,
    String Function()? newId,
  }) : _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final DateTime Function() _now;
  final String Function() _newId;

  @override
  Stream<List<Todo>> watchInbox() => (_db.select(
    _db.todos,
  )..where((t) => t.archived.not())).map(_toTodo).watch().map(inboxOrder);

  @override
  Stream<List<Todo>> watchArchive() =>
      (_db.select(_db.todos)
            ..where((t) => t.archived)
            ..orderBy([
              (t) => OrderingTerm.desc(t.lastEditedAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .map(_toTodo)
          .watch();

  @override
  Future<void> add(DraftCapture draft) async {
    final title = _checkedTitle(draft.title);
    final time = _time();
    await _db.transaction(() async {
      await _db
          .into(_db.todos)
          .insert(
            TodosCompanion.insert(
              id: _newId(),
              title: title,
              priority: Value(draft.priority),
              dueDate: Value(draft.dueDate),
              createdAt: time,
              lastEditedAt: time,
            ),
          );
      await _db.delete(_db.draftCaptures).go();
    });
  }

  @override
  Future<void> edit(
    String id, {
    required String title,
    required Priority priority,
    required Day? dueDate,
  }) async => _change(
    id,
    TodosCompanion(
      title: Value(_checkedTitle(title)),
      priority: Value(priority),
      dueDate: Value(dueDate),
    ),
  );

  @override
  Future<void> tick(String id) => _change(
    id,
    const TodosCompanion(done: Value(true), archived: Value(true)),
  );

  @override
  Future<void> archive(String id) =>
      _change(id, const TodosCompanion(archived: Value(true)));

  @override
  Future<void> putBack(String id) => _change(
    id,
    const TodosCompanion(done: Value(false), archived: Value(false)),
  );

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.todos)..where((t) => t.id.equals(id))).go();

  Future<void> _change(String id, TodosCompanion change) async {
    final changed = await (_db.update(_db.todos)..where((t) => t.id.equals(id)))
        .write(change.copyWith(lastEditedAt: Value(_time())));
    if (changed == 0) throw StateError('There is no to-do with id $id');
  }

  /// The current time as it is saved: UTC, to the millisecond.
  DateTime _time() => DateTime.fromMillisecondsSinceEpoch(
    _now().millisecondsSinceEpoch,
    isUtc: true,
  );

  String _checkedTitle(String text) {
    final title = cleanTitle(text);
    if (title.isEmpty) throw ArgumentError.value(text, 'title', 'is blank');
    return title;
  }

  Todo _toTodo(TodoRow row) => Todo(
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
