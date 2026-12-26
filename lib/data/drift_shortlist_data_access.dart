import 'package:drift/drift.dart';

import '../domain/day.dart';
import '../domain/item.dart';
import '../domain/routine.dart';
import '../domain/shortlist.dart';
import '../domain/shortlist_data_access.dart';
import 'app_database.dart';
import 'drift_routine_data_access.dart';
import 'drift_strategy_data_access.dart';
import 'drift_subtask_data_access.dart';
import 'drift_todo_data_access.dart';
import 'number_settings.dart';
import 'shortlist_queries.dart';

class DriftShortlistDataAccess implements ShortlistDataAccess {
  /// Tests can pass their own clock.
  DriftShortlistDataAccess(this._db, {this._now = DateTime.now});

  final AppDatabase _db;
  final DateTime Function() _now;

  // These turn the rows of each type into items.
  late final _todos = DriftTodoDataAccess(_db);
  late final _strategies = DriftStrategyDataAccess(_db);
  late final _subtasks = DriftSubtaskDataAccess(_db);
  late final _routines = DriftRoutineDataAccess(_db);

  /// Every row with its item, the goal or project of that item, and the
  /// setting. One query, so all of them always match each other.
  late final _query = _db.select(_db.shortlist).join([
    for (final type in ShortlistType.values)
      leftOuterJoin(
        _db.shortlistTable(type),
        _db.isShortlisted(type, _db.shortlistTable(type).asDslTable.id),
      ),
    leftOuterJoin(_db.goals, _db.goals.id.equalsExp(_db.strategies.goalId)),
    leftOuterJoin(
      _db.projects,
      _db.projects.id.equalsExp(_db.subtasks.projectId),
    ),
    leftOuterJoin(
      _db.settings,
      _db.settings.name.equals(NumberSetting.decayDays.savedName),
    ),
  ]);

  @override
  Stream<List<ShortlistEntry>> watch() => _query.watch().map(
    (results) => [for (final result in results) ?_toEntry(result)],
  );

  /// Null if the item is gone, archived, or a routine that was done since.
  ShortlistEntry? _toEntry(TypedResult result) {
    final row = result.readTable(_db.shortlist);
    final table = _db.shortlistTable(row.itemType);
    if (result.readTableOrNull(table) == null) return null;
    final Item item = switch (row.itemType) {
      ShortlistType.todo => _todos.toItem(result),
      ShortlistType.strategy => _strategies.toItem(result),
      ShortlistType.subtask => _subtasks.toItem(result),
      ShortlistType.routine => _routines.toItem(result),
    };
    if (item.archived) return null;
    if (item case Routine(:final lastDone?)
        when lastDone.isAfter(row.addedAt)) {
      return null;
    }
    return ShortlistEntry(
      item: item,
      parentTitle:
          result.readTableOrNull(_db.goals)?.title ??
          result.readTableOrNull(_db.projects)?.title,
      ownDays: row.decayOverride,
      defaultDays: NumberSetting.decayDays.parse(
        result.readTableOrNull(_db.settings),
      ),
      addedAt: row.addedAt,
      resetAt: row.resetAt,
    );
  }

  @override
  Future<void> add(ShortlistType type, String id) => _db.transaction(() async {
    final table = _db.shortlistTable(type);
    final columns = table.asDslTable;
    final open =
        await (_db.selectOnly(table)
              ..addColumns([columns.id])
              ..where(columns.id.equals(id) & columns.archived.not()))
            .getSingleOrNull();
    if (open == null) {
      throw StateError('There is nothing to shortlist with $id');
    }
    final today = Day.of(_now());
    final entries = [
      for (final result in await _query.get()) ?_toEntry(result),
    ];
    if (entries.any(
      (e) => e.type == type && e.item.id == id && e.isListed(today),
    )) {
      return;
    }
    // Replaces the row of an earlier time on the shortlist.
    await _db
        .into(_db.shortlist)
        .insert(
          ShortlistCompanion.insert(
            itemType: type,
            itemId: id,
            addedAt: _currentTime(),
          ),
          mode: InsertMode.insertOrReplace,
        );
  });

  @override
  Future<void> remove(ShortlistType type, String id) =>
      _db.removeFromShortlist(type, id);

  @override
  Future<void> resetDecay(ShortlistType type, String id) => _change(
    _db.isShortlisted(type, Variable(id)) & _db.shortlist.resetAt.isNull(),
    ShortlistCompanion(resetAt: Value(_currentTime())),
  );

  @override
  Future<void> setOwnDays(ShortlistType type, String id, int? days) async {
    if (days != null) {
      RangeError.checkValueInInterval(days, lowestDecayDays, highestDecayDays);
    }
    await _change(
      _db.isShortlisted(type, Variable(id)),
      ShortlistCompanion(decayOverride: Value(days)),
    );
  }

  Future<void> _change(
    Expression<bool> where,
    ShortlistCompanion fields,
  ) async {
    final changed = await (_db.update(
      _db.shortlist,
    )..where((_) => where)).write(fields);
    if (changed == 0) throw StateError('There is nothing to change');
  }

  @override
  Future<void> cleanUp() => _db.transaction(() async {
    await _db.removeMissingFromShortlist();
    final today = Day.of(_now());
    final setting = await _db.readNumber(NumberSetting.decayDays);
    for (final row in await _db.select(_db.shortlist).get()) {
      final days = row.decayOverride ?? setting;
      if (daysAgo(row.resetAt ?? row.addedAt, today) >= days) {
        await _db.removeFromShortlist(row.itemType, row.itemId);
      }
    }
  });

  /// The current time as it is saved: UTC, to the millisecond.
  DateTime _currentTime() => DateTime.fromMillisecondsSinceEpoch(
    _now().millisecondsSinceEpoch,
    isUtc: true,
  );
}
