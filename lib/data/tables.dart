import 'package:drift/drift.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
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

@DataClassName('TodoRow')
class Todos extends ItemTable {
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  TextColumn get dueDate => text().map(const DayConverter()).nullable()();
  IntColumn get priority =>
      integer().map(const PriorityConverter()).withDefault(const Constant(0))();

  @override
  List<String> get customConstraints => [
    "CHECK (trim(title) <> '')",
    'CHECK (archived OR NOT done)',
    'CHECK (priority IN (0, 1, 2))',
    'CHECK (due_date IS date(due_date))',
  ];
}

@DataClassName('GoalRow')
class Goals extends ItemTable {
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

/// What is in the capture box but not saved yet. Never more than one row.
@DataClassName('DraftCaptureRow')
class DraftCaptures extends Table {
  @override
  String get tableName => 'draft_capture';

  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get title => text().withDefault(const Constant(''))();
  IntColumn get priority =>
      integer().map(const PriorityConverter()).withDefault(const Constant(0))();
  TextColumn get dueDate => text().map(const DayConverter()).nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (id = 1)',
    'CHECK (priority IN (0, 1, 2))',
    'CHECK (due_date IS date(due_date))',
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
