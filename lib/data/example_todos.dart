import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import 'app_database.dart';

/// Fills an empty to-do table with examples, so screens have something to show
/// while the app is being built. Does nothing unless this is the [development]
/// version and [seed] is on.
Future<void> addExampleTodos(
  AppDatabase db, {
  required bool development,
  bool seed = const bool.fromEnvironment('SEED', defaultValue: true),
  DateTime? now,
}) async {
  if (!development || !seed) return;
  final time = now ?? DateTime.now();
  await db.transaction(() async {
    if (await db.todos.count().getSingle() > 0) return;
    await db.batch((batch) => batch.insertAll(db.todos, _examples(time)));
  });
}

List<TodosCompanion> _examples(DateTime now) {
  TodosCompanion example(
    String title, {
    required int hoursAgo,
    Priority priority = Priority.none,
    int? dueInDays,
    bool done = false,
    bool archived = false,
  }) {
    final created = DateTime.fromMillisecondsSinceEpoch(
      now.millisecondsSinceEpoch,
      isUtc: true,
    ).subtract(Duration(hours: hoursAgo));
    return TodosCompanion.insert(
      id: const Uuid().v4(),
      title: title,
      done: Value(done),
      dueDate: Value(
        dueInDays == null
            ? null
            : Day.of(DateTime(now.year, now.month, now.day + dueInDays)),
      ),
      priority: Value(priority),
      archived: Value(archived),
      createdAt: created,
      lastEditedAt: created,
    );
  }

  return [
    example(
      'Renew passport',
      hoursAgo: 200,
      priority: Priority.twoFlags,
      dueInDays: 21,
    ),
    example(
      'Pay the electricity bill',
      hoursAgo: 90,
      priority: Priority.twoFlags,
      dueInDays: -2,
    ),
    example(
      'Take the package to the post office',
      hoursAgo: 5,
      priority: Priority.oneFlag,
      dueInDays: 0,
    ),
    example(
      'Book a dentist appointment',
      hoursAgo: 48,
      priority: Priority.oneFlag,
    ),
    example('Return library books', hoursAgo: 30, dueInDays: 1),
    example('Buy light bulbs', hoursAgo: 3),
    example('Look up how to descale the kettle', hoursAgo: 26),
    example(
      'Ask the building manager about the hallway light that keeps '
      'flickering, the front door that does not always close by itself, and '
      'whether the storage room can be opened on weekends, because the last '
      'notice only mentioned weekdays',
      hoursAgo: 70,
    ),
    example('Water the plants', hoursAgo: 60, done: true, archived: true),
    example('Compare phone plans', hoursAgo: 120, archived: true),
  ];
}
