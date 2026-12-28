import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import '../domain/strategy.dart';
import 'app_database.dart';
import 'tables.dart';

/// Fills empty tables with examples, so screens have something to show while the
/// app is being built. Does nothing unless this is the [development] version and
/// [seed] is on.
Future<void> addExamples(
  AppDatabase db, {
  required bool development,
  bool seed = const bool.fromEnvironment('SEED', defaultValue: true),
  DateTime? now,
}) async {
  if (!development || !seed) return;
  final time = now ?? DateTime.now();
  await db.transaction(() async {
    if (await db.todos.count().getSingle() == 0) {
      await db.batch((batch) => batch.insertAll(db.todos, _todos(time)));
    }
    if (await db.goals.count().getSingle() == 0) {
      final (goals, strategies) = _goals(time);
      await db.batch(
        (batch) => batch
          ..insertAll(db.goals, goals)
          ..insertAll(db.strategies, strategies),
      );
    }
    if (await db.projects.count().getSingle() == 0) {
      final goalId = await _openWithTitle(db, db.goals, _linkedGoal);
      final (projects, subtasks) = _projects(time, goalId: goalId);
      await db.batch(
        (batch) => batch
          ..insertAll(db.projects, projects)
          ..insertAll(db.subtasks, subtasks),
      );
    }
    if (await db.routines.count().getSingle() == 0) {
      await db.batch((batch) => batch.insertAll(db.routines, _routines(time)));
    }
    if (await db.notes.count().getSingle() == 0) {
      final notes = _notes(
        time,
        goalId: await _openWithTitle(db, db.goals, _linkedGoal),
        projectId: await _openWithTitle(db, db.projects, _linkedProject),
      );
      await db.batch((batch) => batch.insertAll(db.notes, notes));
    }
  });
}

/// The example goal that an example project and example notes are linked to.
const _linkedGoal = 'Grow vegetables';

/// The example project that an example note is linked to.
const _linkedProject = 'Build a garden bed';

/// The id of an item in [table] that is called [title] and is not archived.
Future<String?> _openWithTitle<T extends ItemTable, R>(
  AppDatabase db,
  TableInfo<T, R> table,
  String title,
) async {
  final columns = table.asDslTable;
  final row =
      await (db.selectOnly(table)
            ..addColumns([columns.id])
            ..where(columns.title.equals(title) & columns.archived.not())
            ..limit(1))
          .getSingleOrNull();
  return row?.read(columns.id);
}

DateTime _hoursBefore(DateTime now, int hours) =>
    DateTime.fromMillisecondsSinceEpoch(
      now.millisecondsSinceEpoch,
      isUtc: true,
    ).subtract(Duration(hours: hours));

Day? _daysAfter(DateTime now, int? days) =>
    days == null ? null : Day.of(DateTime(now.year, now.month, now.day + days));

List<TodosCompanion> _todos(DateTime now) {
  TodosCompanion example(
    String title, {
    required int hoursAgo,
    Priority priority = Priority.none,
    int? dueInDays,
    bool done = false,
    bool archived = false,
  }) {
    final created = _hoursBefore(now, hoursAgo);
    return TodosCompanion.insert(
      id: const Uuid().v4(),
      title: title,
      done: Value(done),
      dueDate: Value(_daysAfter(now, dueInDays)),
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

(List<GoalsCompanion>, List<StrategiesCompanion>) _goals(DateTime now) {
  final goals = <GoalsCompanion>[];
  final strategies = <StrategiesCompanion>[];

  /// Adds a goal. The strategies after it belong to it.
  void goal(
    String title, {
    required int hoursAgo,
    bool snooze = false,
    bool archived = false,
  }) {
    final created = _hoursBefore(now, hoursAgo);
    goals.add(
      GoalsCompanion.insert(
        id: const Uuid().v4(),
        title: title,
        snooze: Value(snooze),
        archived: Value(archived),
        createdAt: created,
        lastEditedAt: created,
      ),
    );
  }

  void strategy(
    String title, {
    required int hoursAgo,
    StrategyStatus status = StrategyStatus.notTried,
    StrategyOutcome? outcome,
    String? notes,
    Priority priority = Priority.none,
    int? checkInDays,
    bool archived = false,
  }) {
    final created = _hoursBefore(now, hoursAgo);
    strategies.add(
      StrategiesCompanion.insert(
        id: const Uuid().v4(),
        goalId: goals.last.id.value,
        title: title,
        status: Value(status),
        outcome: Value(outcome),
        outcomeDetail: Value(notes),
        priority: Value(priority),
        checkInDate: Value(_daysAfter(now, checkInDays)),
        archived: Value(archived || status == StrategyStatus.closed),
        createdAt: created,
        lastEditedAt: created,
      ),
    );
  }

  goal(_linkedGoal, hoursAgo: 900);
  strategy(
    'Ask the neighbors what grows well here',
    hoursAgo: 800,
    status: StrategyStatus.trying,
    outcome: StrategyOutcome.mixed,
    notes:
        'Two of six had tips.\nBeans do well, but tomatoes get too little sun.',
    priority: Priority.twoFlags,
    checkInDays: 10,
  );
  strategy(
    'Start the seeds indoors',
    hoursAgo: 700,
    status: StrategyStatus.trying,
    priority: Priority.oneFlag,
  );
  strategy(
    'Visit the community garden once a month',
    hoursAgo: 500,
    priority: Priority.oneFlag,
    checkInDays: 30,
  );
  strategy('Collect rainwater for watering', hoursAgo: 400);
  strategy(
    'Write down what was planted in each spot, with one picture, when it came '
    'up, how much it was watered, and what I would do differently, so there '
    'is something to look back on when planning the next year',
    hoursAgo: 300,
  );
  strategy(
    'Grow herbs on the windowsill',
    hoursAgo: 850,
    status: StrategyStatus.closed,
    outcome: StrategyOutcome.didNotWork,
    notes: 'Four pots, and none lasted a month.',
  );
  strategy('Rent a greenhouse', hoursAgo: 600, archived: true);

  goal('Eat better', hoursAgo: 700);
  strategy(
    'Cook on Sundays for the week',
    hoursAgo: 650,
    status: StrategyStatus.trying,
    outcome: StrategyOutcome.worked,
    checkInDays: 0,
  );
  strategy('Keep fruit on the counter', hoursAgo: 640, checkInDays: -3);

  goal('Read more', hoursAgo: 300);

  goal('Learn to play the guitar', hoursAgo: 600, snooze: true);
  strategy(
    'Ten minutes every morning',
    hoursAgo: 590,
    status: StrategyStatus.trying,
    // Not pointed out, because the goal is snoozed.
    checkInDays: -5,
  );

  goal('Run a half marathon', hoursAgo: 1500, archived: true);
  strategy(
    'Follow a twelve-week plan',
    hoursAgo: 1400,
    status: StrategyStatus.closed,
    outcome: StrategyOutcome.worked,
  );

  return (goals, strategies);
}

/// The first project serves the goal with [goalId], if there is one.
(List<ProjectsCompanion>, List<SubtasksCompanion>) _projects(
  DateTime now, {
  required String? goalId,
}) {
  final projects = <ProjectsCompanion>[];
  final subtasks = <SubtasksCompanion>[];

  /// Adds a project. The subtasks after it belong to it.
  void project(
    String title, {
    required int hoursAgo,
    String? goalId,
    int? endInDays,
    bool snooze = false,
    bool archived = false,
  }) {
    final created = _hoursBefore(now, hoursAgo);
    projects.add(
      ProjectsCompanion.insert(
        id: const Uuid().v4(),
        goalId: Value(goalId),
        title: title,
        endDate: Value(_daysAfter(now, endInDays)),
        snooze: Value(snooze),
        archived: Value(archived),
        createdAt: created,
        lastEditedAt: created,
      ),
    );
  }

  void subtask(
    String title, {
    required int hoursAgo,
    Priority priority = Priority.none,
    int? dueInDays,
    bool done = false,
    bool archived = false,
  }) {
    final created = _hoursBefore(now, hoursAgo);
    subtasks.add(
      SubtasksCompanion.insert(
        id: const Uuid().v4(),
        projectId: projects.last.id.value,
        title: title,
        done: Value(done),
        dueDate: Value(_daysAfter(now, dueInDays)),
        priority: Value(priority),
        archived: Value(archived || done),
        createdAt: created,
        lastEditedAt: created,
      ),
    );
  }

  project(_linkedProject, hoursAgo: 500, goalId: goalId, endInDays: 45);
  subtask('Pick a sunny spot', hoursAgo: 499, done: true);
  subtask('Measure the space', hoursAgo: 498, dueInDays: 0);
  subtask(
    'Compare wood, brick and metal for the sides, looking at what each one '
    'costs, how long it lasts outdoors, how heavy it is to carry, and '
    'whether it needs to be treated before the soil goes in',
    hoursAgo: 497,
  );
  subtask(
    'Ask a friend to help carry the soil',
    hoursAgo: 496,
    priority: Priority.oneFlag,
    dueInDays: 20,
  );
  subtask(
    'Order the wood',
    hoursAgo: 495,
    priority: Priority.twoFlags,
    dueInDays: 7,
  );
  subtask('Add a bench', hoursAgo: 494, archived: true);

  project('Paint the hallway', hoursAgo: 400, endInDays: -1);
  subtask('Buy paint and tape', hoursAgo: 399, dueInDays: -4);
  subtask('Move the shoe rack', hoursAgo: 398);

  project('Plan a weekend trip', hoursAgo: 200);

  project('Digitize old photos', hoursAgo: 800, endInDays: -30, snooze: true);
  // Not pointed out, because the project is snoozed.
  subtask('Borrow a scanner', hoursAgo: 799, dueInDays: -40);

  project('Set up the home office', hoursAgo: 1600, archived: true);
  subtask('Assemble the desk', hoursAgo: 1590, done: true);

  return (projects, subtasks);
}

List<RoutinesCompanion> _routines(DateTime now) {
  RoutinesCompanion example(
    String title, {
    int? doneDaysAgo,
    bool archived = false,
  }) {
    final created = _hoursBefore(now, 1200);
    final lastDone = doneDaysAgo == null
        ? null
        : DateTime(
            now.year,
            now.month,
            now.day - doneDaysAgo,
            now.hour,
            now.minute,
          ).toUtc();
    return RoutinesCompanion.insert(
      id: const Uuid().v4(),
      title: title,
      lastDone: Value(lastDone),
      archived: Value(archived),
      createdAt: created,
      lastEditedAt: lastDone ?? created,
    );
  }

  return [
    example('Descale the kettle'),
    example('Do the dishes', doneDaysAgo: 0),
    example('Take out the recycling', doneDaysAgo: 1),
    example('Do the laundry', doneDaysAgo: 5),
    example(
      'Clean the bathroom, including the mirror, the shower drain, the floor '
      'behind the door and the shelf where the dust always comes back first',
      doneDaysAgo: 12,
    ),
    example('Back up the photos on the phone', doneDaysAgo: 40),
    example('Stretch before bed', doneDaysAgo: 25, archived: true),
  ];
}

/// Leaves out the notes of a goal or project that is not there.
List<NotesCompanion> _notes(
  DateTime now, {
  required String? goalId,
  required String? projectId,
}) {
  NotesCompanion example(
    String content, {
    String? title,
    required int hoursAgo,
    String? goalId,
    String? projectId,
    bool archived = false,
  }) {
    final created = _hoursBefore(now, hoursAgo);
    return NotesCompanion.insert(
      id: const Uuid().v4(),
      title: Value(title),
      content: content,
      goalId: Value(goalId),
      projectId: Value(projectId),
      archived: Value(archived),
      createdAt: created,
      lastEditedAt: created,
    );
  }

  return [
    example(
      'A small lamp for the desk\nTickets for the science museum',
      title: 'Present ideas',
      hoursAgo: 4,
    ),
    example(
      'The bakery on the corner closes at two on Saturdays, but the one next '
      'to the station stays open until six and often has bread left.\n\n'
      'Things to try there:\n'
      '- the rye loaf with seeds\n'
      '- the plum cake, only in autumn\n'
      '- the small cheese rolls\n\n'
      'They take orders by phone until noon the day before.',
      hoursAgo: 100,
    ),
    example(
      'The old library card still works at the new building.',
      hoursAgo: 900,
      archived: true,
    ),
    if (goalId != null) ...[
      example(
        'Beans and lettuce did well.\nThe tomatoes needed more sun.',
        title: 'What grew last year',
        hoursAgo: 60,
        goalId: goalId,
      ),
      example(
        'The community garden swaps seeds in early spring.',
        hoursAgo: 300,
        goalId: goalId,
      ),
    ],
    if (projectId != null)
      example(
        'Raised beds dry out faster, so maybe put it near the tap. Ask what '
        'the neighbors used for theirs.',
        title: 'Where to put it',
        hoursAgo: 480,
        projectId: projectId,
      ),
  ];
}
