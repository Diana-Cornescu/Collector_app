import 'package:drift/drift.dart';

import '../domain/goal.dart';
import '../domain/goal_data_access.dart';
import 'app_database.dart';
import 'drift_item_data_access.dart';
import 'tables.dart';

class DriftGoalDataAccess extends DriftItemDataAccess<Goals, GoalRow, Goal>
    implements GoalDataAccess {
  DriftGoalDataAccess(AppDatabase db, {super.now, super.newId})
    : super(db, db.goals);

  late final _open = _ofStrategies(
    db.strategies.id.count(filter: db.strategies.archived.not()),
  );
  late final _archived = _ofStrategies(
    db.strategies.id.count(filter: db.strategies.archived),
  );
  late final _nextCheckIn = _ofStrategies(
    db.strategies.checkInDate.min(filter: db.strategies.archived.not()),
  );

  /// [value] worked out from the strategies of each goal.
  Expression<V> _ofStrategies<V extends Object>(Expression<V> value) =>
      subqueryExpression(
        db.selectOnly(db.strategies)
          ..addColumns([value])
          ..where(db.strategies.goalId.equalsExp(db.goals.id)),
      );

  @override
  List<Expression> get extraColumns => [_open, _archived, _nextCheckIn];

  @override
  Stream<Goal?> watchOne(String id) =>
      watch((t) => t.id.equals(id)).map((goals) => goals.firstOrNull);

  @override
  Future<void> add(String title) async {
    final checked = checkedTitle(title);
    await insert(
      (id, time) => GoalsCompanion.insert(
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
    required bool snooze,
  }) async => change(
    id,
    GoalsCompanion(title: Value(checkedTitle(title)), snooze: Value(snooze)),
  );

  @override
  Goal toItem(TypedResult result) {
    final row = result.readTable(table);
    final nextCheckIn = result.read(_nextCheckIn);
    return Goal(
      id: row.id,
      title: row.title,
      snooze: row.snooze,
      archived: row.archived,
      createdAt: row.createdAt,
      lastEditedAt: row.lastEditedAt,
      openStrategies: result.read(_open)!,
      archivedStrategies: result.read(_archived)!,
      nextCheckIn: nextCheckIn == null
          ? null
          : const DayConverter().fromSql(nextCheckIn),
    );
  }
}
