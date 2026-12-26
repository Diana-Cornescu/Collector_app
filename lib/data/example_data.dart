import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import '../domain/strategy.dart';
import 'app_database.dart';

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
      final goal =
          await (db.select(db.goals)
                ..where((g) => g.title.equals(_linkedGoal) & g.archived.not())
                ..limit(1))
              .getSingleOrNull();
      final (projects, subtasks) = _projects(time, goalId: goal?.id);
      await db.batch(
        (batch) => batch
          ..insertAll(db.projects, projects)
          ..insertAll(db.subtasks, subtasks),
      );
    }
  });
}

/// The example goal that an example project is linked to.
const _linkedGoal = 'Get a new job';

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
    'Ask former coworkers about openings',
    hoursAgo: 800,
    status: StrategyStatus.trying,
    outcome: StrategyOutcome.mixed,
    notes: 'Two replies out of six.\nPeople answer calls more than emails.',
    priority: Priority.twoFlags,
    checkInDays: 10,
  );
  strategy(
    'Tailor the résumé to each posting',
    hoursAgo: 700,
    status: StrategyStatus.trying,
    priority: Priority.oneFlag,
  );
  strategy(
    'Go to one meetup a month',
    hoursAgo: 500,
    priority: Priority.oneFlag,
    checkInDays: 30,
  );
  strategy('Update the portfolio site', hoursAgo: 400);
  strategy(
    'Write a short post about each finished project, with one picture, what '
    'the problem was, what I tried first, and what I would do differently, so '
    'there is something to send when someone asks for examples',
    hoursAgo: 300,
  );
  strategy(
    'Apply to every posting on one job board',
    hoursAgo: 850,
    status: StrategyStatus.closed,
    outcome: StrategyOutcome.didNotWork,
    notes: 'Forty applications and no interviews.',
  );
  strategy('Hire a career coach', hoursAgo: 600, archived: true);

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

  project(
    'Build a portfolio site',
    hoursAgo: 500,
    goalId: goalId,
    endInDays: 45,
  );
  subtask('Pick a domain name', hoursAgo: 499, done: true);
  subtask('Choose three projects to show', hoursAgo: 498, dueInDays: 0);
  subtask(
    'Write a page for each project that says what the problem was, what was '
    'built, which parts were hardest, and what changed afterwards, with one '
    'picture near the top and a link to the code at the end',
    hoursAgo: 497,
  );
  subtask(
    'Ask a friend to proofread',
    hoursAgo: 496,
    priority: Priority.oneFlag,
    dueInDays: 20,
  );
  subtask(
    'Renew the hosting plan',
    hoursAgo: 495,
    priority: Priority.twoFlags,
    dueInDays: 7,
  );
  subtask('Add a blog', hoursAgo: 494, archived: true);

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
