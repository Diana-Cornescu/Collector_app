import 'package:drift/drift.dart';

import '../domain/day.dart';
import '../domain/routine.dart';
import '../domain/routine_data_access.dart';
import '../domain/shortlist.dart';
import 'app_database.dart';
import 'drift_item_data_access.dart';
import 'drift_pinnable_data_access.dart';
import 'tables.dart';

class DriftRoutineDataAccess
    extends DriftItemDataAccess<Routines, RoutineRow, Routine>
    with DriftPinnableDataAccess
    implements RoutineDataAccess {
  DriftRoutineDataAccess(AppDatabase db, {super.now, super.newId})
    : super(db, db.routines);

  @override
  ShortlistType get shortlistType => ShortlistType.routine;

  @override
  Stream<List<Routine>> watchOpen() => super.watchOpen().map(routineOrder);

  @override
  Future<void> add(String title) async {
    final checked = checkedTitle(title);
    await insert(
      (id, time) => RoutinesCompanion.insert(
        id: id,
        title: checked,
        createdAt: time,
        lastEditedAt: time,
      ),
    );
  }

  @override
  Future<void> edit(
    String id, {
    required String title,
    required Day? lastDone,
  }) async {
    final checked = checkedTitle(title);
    await db.transaction(() async {
      final before = await (db.select(
        table,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      await change(
        id,
        RoutinesCompanion(
          title: Value(checked),
          lastDone: Value(
            lastDoneOn(lastDone, before: before?.lastDone, now: currentTime()),
          ),
        ),
      );
    });
  }

  @override
  Future<void> markDone(String id) => restoreLastDone(id, currentTime());

  @override
  Future<void> restoreLastDone(String id, DateTime? lastDone) =>
      change(id, RoutinesCompanion(lastDone: Value(lastDone)));

  @override
  Routine toItem(TypedResult result) {
    final row = result.readTable(table);
    return Routine(
      id: row.id,
      title: row.title,
      lastDone: row.lastDone,
      pinned: row.pinned,
      archived: row.archived,
      createdAt: row.createdAt,
      lastEditedAt: row.lastEditedAt,
    );
  }
}
