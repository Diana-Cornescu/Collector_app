import 'package:drift/drift.dart';

import '../domain/day.dart';
import '../domain/project.dart';
import '../domain/project_data_access.dart';
import 'app_database.dart';
import 'drift_item_data_access.dart';
import 'drift_pinnable_data_access.dart';
import 'tables.dart';

class DriftProjectDataAccess
    extends DriftItemDataAccess<Projects, ProjectRow, Project>
    with DriftPinnableDataAccess
    implements ProjectDataAccess {
  DriftProjectDataAccess(AppDatabase db, {super.now, super.newId})
    : super(db, db.projects);

  late final _goalTitle = _ofGoal(db.goals.title);
  late final _goalArchived = _ofGoal(db.goals.archived);
  late final _open = _ofSubtasks(
    db.subtasks.id.count(filter: db.subtasks.archived.not()),
  );
  late final _archived = _ofSubtasks(
    db.subtasks.id.count(filter: db.subtasks.archived),
  );
  late final _nextDueDate = _ofSubtasks(
    db.subtasks.dueDate.min(filter: db.subtasks.archived.not()),
  );

  late final _notes = related(
    db.notes,
    db.notes.id.count(),
    db.notes.projectId.equalsExp(db.projects.id),
  );

  Expression<V> _ofGoal<V extends Object>(Expression<V> value) =>
      related(db.goals, value, db.goals.id.equalsExp(db.projects.goalId));

  Expression<V> _ofSubtasks<V extends Object>(Expression<V> value) => related(
    db.subtasks,
    value,
    db.subtasks.projectId.equalsExp(db.projects.id),
  );

  @override
  List<Expression> get extraColumns => [
    _goalTitle,
    _goalArchived,
    _open,
    _archived,
    _nextDueDate,
    _notes,
  ];

  @override
  Stream<List<Project>> watchGoal(String goalId) =>
      watch((t) => t.goalId.equals(goalId) & t.archived.not());

  @override
  Future<void> add(String title) async {
    final checked = checkedTitle(title);
    await insert(
      (id, time) => ProjectsCompanion.insert(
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
    required String? goalId,
    required Day? endDate,
    required bool snooze,
  }) async => change(
    id,
    ProjectsCompanion(
      title: Value(checkedTitle(title)),
      goalId: Value(goalId),
      endDate: Value(endDate),
      snooze: Value(snooze),
    ),
  );

  @override
  Project toItem(TypedResult result) {
    final row = result.readTable(table);
    final nextDueDate = result.read(_nextDueDate);
    return Project(
      id: row.id,
      title: row.title,
      goal: switch (row.goalId) {
        null => null,
        final id => (
          id: id,
          title: result.read(_goalTitle)!,
          archived: result.read(_goalArchived)!,
        ),
      },
      endDate: row.endDate,
      snooze: row.snooze,
      pinned: row.pinned,
      archived: row.archived,
      createdAt: row.createdAt,
      lastEditedAt: row.lastEditedAt,
      openSubtasks: result.read(_open)!,
      archivedSubtasks: result.read(_archived)!,
      nextDueDate: nextDueDate == null
          ? null
          : const DayConverter().fromSql(nextDueDate),
      linkedNotes: result.read(_notes)!,
    );
  }
}
