import 'package:collector/domain/day.dart';
import 'package:collector/domain/item.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/strategy.dart';
import 'package:collector/domain/strategy_data_access.dart';

import 'fake_item_data_access.dart';

class FakeStrategyDataAccess extends FakeItemDataAccess<Strategy>
    implements StrategyDataAccess {
  FakeStrategyDataAccess([super.strategies = const []]);

  @override
  Stream<GoalStrategies> watchGoal(String goalId) => watch(() {
    final ofGoal = all.where((s) => s.goalId == goalId);
    return (
      open: strategyOrder(ofGoal.where((s) => !s.archived)),
      archived: ofGoal.where((s) => s.archived).toList()
        ..sort((a, b) => b.lastEditedAt.compareTo(a.lastEditedAt)),
    );
  });

  @override
  Future<void> add(String goalId, String title) => addNew(
    (id, time) => Strategy(
      id: id,
      goalId: goalId,
      title: cleanTitle(title),
      status: StrategyStatus.notTried,
      outcome: null,
      notes: null,
      priority: Priority.none,
      checkInDate: null,
      archived: false,
      createdAt: time,
      lastEditedAt: time,
    ),
  );

  @override
  Future<void> edit(
    String id, {
    required String title,
    required StrategyStatus status,
    required StrategyOutcome? outcome,
    required String notes,
    required Priority priority,
    required Day? checkInDate,
  }) async {
    final old = this[id]!;
    save(
      Strategy(
        id: id,
        goalId: old.goalId,
        title: cleanTitle(title),
        status: status,
        outcome: outcome,
        notes: cleanNotes(notes),
        priority: priority,
        checkInDate: checkInDate,
        archived: old.archived || status == StrategyStatus.closed,
        createdAt: old.createdAt,
        lastEditedAt: time(),
      ),
    );
  }

  @override
  Future<void> archive(String id) => _move(id, archived: true);

  @override
  Future<void> putBack(
    String id, {
    StrategyStatus status = StrategyStatus.trying,
    bool undo = false,
  }) {
    putBacks.add((id: id, undo: undo));
    return _move(
      id,
      archived: false,
      status: this[id]!.status == StrategyStatus.closed ? status : null,
    );
  }

  Future<void> _move(
    String id, {
    required bool archived,
    StrategyStatus? status,
  }) async {
    final old = this[id]!;
    save(
      Strategy(
        id: id,
        goalId: old.goalId,
        title: old.title,
        status: status ?? old.status,
        outcome: old.outcome,
        notes: old.notes,
        priority: old.priority,
        checkInDate: old.checkInDate,
        archived: archived,
        createdAt: old.createdAt,
        lastEditedAt: time(),
      ),
    );
  }
}
