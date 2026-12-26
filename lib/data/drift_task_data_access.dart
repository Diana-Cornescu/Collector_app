import 'package:drift/drift.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import '../domain/task.dart';
import 'drift_item_data_access.dart';
import 'tables.dart';

/// Saves and loads one type of task.
abstract class DriftTaskDataAccess<T extends TaskTable, R, I extends Task>
    extends DriftItemDataAccess<T, R, I>
    implements TaskDataAccess {
  DriftTaskDataAccess(super.db, super.table, {super.now, super.newId});

  @override
  Future<void> edit(
    String id, {
    required String title,
    required Priority priority,
    required Day? dueDate,
  }) async => change(
    id,
    RawValuesInsertable({
      'title': Variable(checkedTitle(title)),
      'priority': Variable(const PriorityConverter().toSql(priority)),
      'due_date': Variable(
        dueDate == null ? null : const DayConverter().toSql(dueDate),
      ),
    }),
  );

  @override
  Future<void> tick(String id) => change(id, _done(true));

  @override
  Future<void> putBack(String id, {bool undo = false}) =>
      takeOut(id, _done(false), undo: undo);

  /// A task is archived when it is done, and open when it is not.
  Insertable<R> _done(bool done) =>
      RawValuesInsertable({'done': Variable(done), 'archived': Variable(done)});
}
