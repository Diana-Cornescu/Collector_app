import 'package:collector/domain/goal.dart';
import 'package:collector/domain/goal_data_access.dart';
import 'package:collector/domain/item.dart';

import 'fake_item_data_access.dart';
import 'fake_pinnable_data_access.dart';

class FakeGoalDataAccess extends FakeItemDataAccess<Goal>
    with FakePinnableDataAccess<Goal>
    implements GoalDataAccess {
  FakeGoalDataAccess([super.goals = const []]);

  @override
  Stream<List<Goal>> watchOpen() =>
      watch(() => all.where((g) => !g.archived).toList());

  @override
  Stream<Goal?> watchOne(String id) => watch(() => this[id]);

  @override
  Future<void> add(String title) => addNew(
    (id, time) => Goal(
      id: id,
      title: cleanTitle(title),
      snooze: false,
      pinned: false,
      archived: false,
      createdAt: time,
      lastEditedAt: time,
      openStrategies: 0,
      archivedStrategies: 0,
      nextCheckIn: null,
      linkedProjects: 0,
    ),
  );

  @override
  Future<void> edit(String id, {required String title, required bool snooze}) =>
      _change(id, title: cleanTitle(title), snooze: snooze);

  @override
  Future<void> archive(String id) => _change(id, archived: true);

  @override
  Future<void> takeOut(String id) => _change(id, archived: false);

  @override
  Future<void> setPinned(String id, bool pinned) => _change(id, pinned: pinned);

  Future<void> _change(
    String id, {
    String? title,
    bool? snooze,
    bool? pinned,
    bool? archived,
  }) async {
    final goal = this[id]!;
    save(
      Goal(
        id: id,
        title: title ?? goal.title,
        snooze: snooze ?? goal.snooze,
        pinned: pinned ?? (archived == null && goal.pinned),
        archived: archived ?? goal.archived,
        createdAt: goal.createdAt,
        lastEditedAt: time(),
        openStrategies: goal.openStrategies,
        archivedStrategies: goal.archivedStrategies,
        nextCheckIn: goal.nextCheckIn,
        linkedProjects: goal.linkedProjects,
        linkedNotes: goal.linkedNotes,
      ),
    );
  }
}
