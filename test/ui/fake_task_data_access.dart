import 'package:collector/domain/day.dart';
import 'package:collector/domain/item.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/task.dart';

import 'fake_item_data_access.dart';

abstract class FakeTaskDataAccess<T extends Task> extends FakeItemDataAccess<T>
    implements TaskDataAccess {
  FakeTaskDataAccess(super.tasks);

  /// [old] with these fields and a new edit time.
  T copy(
    T old, {
    required String title,
    required Priority priority,
    required Day? dueDate,
    required bool done,
    required bool archived,
  });

  @override
  Future<void> edit(
    String id, {
    required String title,
    required Priority priority,
    required Day? dueDate,
  }) async {
    final old = this[id]!;
    save(
      copy(
        old,
        title: cleanTitle(title),
        priority: priority,
        dueDate: dueDate,
        done: old.done,
        archived: old.archived,
      ),
    );
  }

  @override
  Future<void> tick(String id) => _move(id, done: true, archived: true);

  @override
  Future<void> archive(String id) =>
      _move(id, done: this[id]!.done, archived: true);

  @override
  Future<void> putBack(String id, {bool undo = false}) {
    putBacks.add((id: id, undo: undo));
    return reopen(id);
  }

  Future<void> reopen(String id) => _move(id, done: false, archived: false);

  Future<void> _move(
    String id, {
    required bool done,
    required bool archived,
  }) async {
    final old = this[id]!;
    save(
      copy(
        old,
        title: old.title,
        priority: old.priority,
        dueDate: old.dueDate,
        done: done,
        archived: archived,
      ),
    );
  }
}
