import 'package:drift/drift.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import '../domain/strategy.dart';
import '../domain/strategy_data_access.dart';
import 'app_database.dart';
import 'drift_item_data_access.dart';
import 'tables.dart';

class DriftStrategyDataAccess
    extends DriftItemDataAccess<Strategies, StrategyRow, Strategy>
    implements StrategyDataAccess {
  DriftStrategyDataAccess(AppDatabase db, {super.now, super.newId})
    : super(db, db.strategies);

  @override
  Stream<GoalStrategies> watchGoal(String goalId) =>
      watch((t) => t.goalId.equals(goalId)).map(
        (all) => (
          open: strategyOrder(all.where((s) => !s.archived)),
          archived: [
            for (final s in all)
              if (s.archived) s,
          ],
        ),
      );

  @override
  Future<void> add(String goalId, String title) async {
    final checked = checkedTitle(title);
    await insert(
      (id, time) => StrategiesCompanion.insert(
        id: id,
        goalId: goalId,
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
    required StrategyStatus status,
    required StrategyOutcome? outcome,
    required String notes,
    required Priority priority,
    required Day? checkInDate,
  }) async => change(
    id,
    StrategiesCompanion(
      title: Value(checkedTitle(title)),
      status: Value(status),
      outcome: Value(outcome),
      outcomeDetail: Value(cleanNotes(notes)),
      priority: Value(priority),
      checkInDate: Value(checkInDate),
      archived: status == StrategyStatus.closed
          ? const Value(true)
          : const Value.absent(),
    ),
  );

  @override
  Future<void> putBack(
    String id, {
    StrategyStatus status = StrategyStatus.trying,
  }) => change(
    id,
    RawValuesInsertable({
      'archived': const Constant(false),
      'status': Constant(status.name).iif(
        db.strategies.status.equalsValue(StrategyStatus.closed),
        db.strategies.status,
      ),
    }),
  );

  @override
  Strategy toItem(TypedResult result) {
    final row = result.readTable(table);
    return Strategy(
      id: row.id,
      goalId: row.goalId,
      title: row.title,
      status: row.status,
      outcome: row.outcome,
      notes: row.outcomeDetail,
      priority: row.priority,
      checkInDate: row.checkInDate,
      archived: row.archived,
      createdAt: row.createdAt,
      lastEditedAt: row.lastEditedAt,
    );
  }
}
