import 'package:drift/drift.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import '../domain/shortlist.dart';
import '../domain/strategy.dart';

// Write each constraint below as plain text, not a shared constant: the schema
// snapshots leave out anything else. `date()` in SQLite rewrites or drops
// whatever is not a real `YYYY-MM-DD` date, so the comparison refuses it.

/// The columns every item has.
abstract class ItemTable extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastEditedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The columns every task has.
mixin TaskTable on ItemTable {
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  TextColumn get dueDate => text().map(const DayConverter()).nullable()();
  IntColumn get priority =>
      integer().map(const PriorityConverter()).withDefault(const Constant(0))();
}

/// The column of every type that can be pinned to the top of its page.
mixin PinTable on ItemTable {
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
}

@DataClassName('TodoRow')
class Todos extends ItemTable with TaskTable, PinTable {
  @override
  List<String> get customConstraints => [
    "CHECK (trim(title) <> '')",
    'CHECK (archived OR NOT done)',
    'CHECK (priority IN (0, 1, 2))',
    'CHECK (due_date IS date(due_date))',
  ];
}

@DataClassName('GoalRow')
class Goals extends ItemTable with PinTable {
  BoolColumn get snooze => boolean().withDefault(const Constant(false))();

  @override
  List<String> get customConstraints => ["CHECK (trim(title) <> '')"];
}

@DataClassName('StrategyRow')
@TableIndex(name: 'strategies_goal_id', columns: {#goalId})
class Strategies extends ItemTable {
  TextColumn get goalId =>
      text().references(Goals, #id, onDelete: KeyAction.cascade)();
  TextColumn get status =>
      textEnum<StrategyStatus>().withDefault(const Constant('notTried'))();
  TextColumn get outcome => textEnum<StrategyOutcome>().nullable()();
  TextColumn get outcomeDetail => text().nullable()();
  IntColumn get priority =>
      integer().map(const PriorityConverter()).withDefault(const Constant(0))();
  TextColumn get checkInDate => text().map(const DayConverter()).nullable()();

  @override
  List<String> get customConstraints => [
    "CHECK (trim(title) <> '')",
    "CHECK (status IN ('notTried', 'trying', 'closed'))",
    "CHECK (archived OR status <> 'closed')",
    "CHECK (outcome IN ('worked', 'didNotWork', 'mixed'))",
    'CHECK (priority IN (0, 1, 2))',
    'CHECK (check_in_date IS date(check_in_date))',
  ];
}

@DataClassName('ProjectRow')
@TableIndex(name: 'projects_goal_id', columns: {#goalId})
class Projects extends ItemTable with PinTable {
  TextColumn get goalId =>
      text().nullable().references(Goals, #id, onDelete: KeyAction.setNull)();
  TextColumn get endDate => text().map(const DayConverter()).nullable()();
  BoolColumn get snooze => boolean().withDefault(const Constant(false))();

  @override
  List<String> get customConstraints => [
    "CHECK (trim(title) <> '')",
    'CHECK (end_date IS date(end_date))',
  ];
}

@DataClassName('SubtaskRow')
@TableIndex(name: 'subtasks_project_id', columns: {#projectId})
class Subtasks extends ItemTable with TaskTable {
  TextColumn get projectId =>
      text().references(Projects, #id, onDelete: KeyAction.cascade)();

  @override
  List<String> get customConstraints => [
    "CHECK (trim(title) <> '')",
    'CHECK (archived OR NOT done)',
    'CHECK (priority IN (0, 1, 2))',
    'CHECK (due_date IS date(due_date))',
  ];
}

@DataClassName('RoutineRow')
class Routines extends ItemTable with PinTable {
  DateTimeColumn get lastDone => dateTime().nullable()();

  @override
  List<String> get customConstraints => ["CHECK (trim(title) <> '')"];
}

/// Text, linked to a goal, a project or nothing.
@DataClassName('NoteRow')
@TableIndex(name: 'notes_goal_id', columns: {#goalId})
@TableIndex(name: 'notes_project_id', columns: {#projectId})
class Notes extends ItemTable {
  @override
  TextColumn get title => text().nullable()();
  TextColumn get content => text()();
  TextColumn get goalId =>
      text().nullable().references(Goals, #id, onDelete: KeyAction.setNull)();
  TextColumn get projectId => text().nullable().references(
    Projects,
    #id,
    onDelete: KeyAction.setNull,
  )();

  @override
  List<String> get customConstraints => [
    "CHECK (trim(title) <> '')",
    "CHECK (title IS NOT NULL OR trim(content) <> '')",
    'CHECK (goal_id IS NULL OR project_id IS NULL)',
  ];
}

/// One row per setting. A setting that was never changed has no row.
@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {name};

  @override
  List<String> get customConstraints => [
    "CHECK (trim(name) <> '')",
    "CHECK (trim(value) <> '')",
  ];
}

/// One row per item put on the shortlist. The database cannot check that the
/// item exists, because [itemId] can be in any of four tables.
@DataClassName('ShortlistRow')
class Shortlist extends Table {
  TextColumn get itemType => textEnum<ShortlistType>()();
  TextColumn get itemId => text()();

  /// The item's own number of days, if it does not follow the setting.
  IntColumn get decayOverride => integer().nullable()();
  DateTimeColumn get addedAt => dateTime()();

  /// When the decay was reset, which can be done once.
  DateTimeColumn get resetAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {itemType, itemId};

  @override
  List<String> get customConstraints => [
    "CHECK (item_type IN ('todo', 'strategy', 'subtask', 'routine'))",
    'CHECK (decay_override BETWEEN 1 AND 30)',
  ];
}

class DayConverter extends TypeConverter<Day, String> {
  const DayConverter();

  @override
  Day fromSql(String fromDb) => Day.parse(fromDb);

  @override
  String toSql(Day value) => '$value';
}

class PriorityConverter extends TypeConverter<Priority, int> {
  const PriorityConverter();

  @override
  Priority fromSql(int fromDb) => Priority.fromFlags(fromDb);

  @override
  int toSql(Priority value) => value.flags;
}
