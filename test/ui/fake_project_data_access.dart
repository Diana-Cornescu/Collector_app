import 'package:collector/domain/day.dart';
import 'package:collector/domain/item.dart';
import 'package:collector/domain/project.dart';
import 'package:collector/domain/project_data_access.dart';

import 'fake_goal_data_access.dart';
import 'fake_item_data_access.dart';
import 'fake_pinnable_data_access.dart';

class FakeProjectDataAccess extends FakeItemDataAccess<Project>
    with FakePinnableDataAccess<Project>
    implements ProjectDataAccess {
  /// Projects can be linked to the given [goals].
  FakeProjectDataAccess([super.projects = const [], this.goals]);

  final FakeGoalDataAccess? goals;

  @override
  Stream<List<Project>> watchOpen() =>
      watch(() => all.where((p) => !p.archived).toList());

  @override
  Stream<List<Project>> watchGoal(String goalId) => watch(
    () => all.where((p) => !p.archived && p.goal?.id == goalId).toList(),
  );

  @override
  Stream<Project?> watchOne(String id) => watch(() => this[id]);

  @override
  Future<void> add(String title) => addNew(
    (id, time) => Project(
      id: id,
      title: cleanTitle(title),
      goal: null,
      endDate: null,
      snooze: false,
      pinned: false,
      archived: false,
      createdAt: time,
      lastEditedAt: time,
      openSubtasks: 0,
      archivedSubtasks: 0,
      nextDueDate: null,
    ),
  );

  @override
  Future<void> edit(
    String id, {
    required String title,
    required String? goalId,
    required Day? endDate,
    required bool snooze,
  }) async {
    final old = this[id]!;
    final goal = goalId == null ? null : goals![goalId]!;
    _save(
      old,
      title: cleanTitle(title),
      goal: goal == null
          ? null
          : (id: goal.id, title: goal.title, archived: goal.archived),
      endDate: endDate,
      snooze: snooze,
      pinned: old.pinned,
      archived: old.archived,
    );
  }

  @override
  Future<void> archive(String id) => _setArchived(id, true);

  @override
  Future<void> takeOut(String id) => _setArchived(id, false);

  @override
  Future<void> setPinned(String id, bool pinned) async {
    final old = this[id]!;
    _save(
      old,
      title: old.title,
      goal: old.goal,
      endDate: old.endDate,
      snooze: old.snooze,
      pinned: pinned,
      archived: old.archived,
    );
  }

  Future<void> _setArchived(String id, bool archived) async {
    final old = this[id]!;
    _save(
      old,
      title: old.title,
      goal: old.goal,
      endDate: old.endDate,
      snooze: old.snooze,
      pinned: false,
      archived: archived,
    );
  }

  void _save(
    Project old, {
    required String title,
    required LinkedGoal? goal,
    required Day? endDate,
    required bool snooze,
    required bool pinned,
    required bool archived,
  }) => save(
    Project(
      id: old.id,
      title: title,
      goal: goal,
      endDate: endDate,
      snooze: snooze,
      pinned: pinned,
      archived: archived,
      createdAt: old.createdAt,
      lastEditedAt: time(),
      openSubtasks: old.openSubtasks,
      archivedSubtasks: old.archivedSubtasks,
      nextDueDate: old.nextDueDate,
      linkedNotes: old.linkedNotes,
    ),
  );
}
