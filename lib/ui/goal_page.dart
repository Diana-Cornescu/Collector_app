import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/goal.dart';
import '../domain/goal_data_access.dart';
import '../domain/item.dart';
import '../domain/note.dart';
import '../domain/note_data_access.dart';
import '../domain/project.dart';
import '../domain/project_data_access.dart';
import '../domain/shortlist_data_access.dart';
import '../domain/snoozable_item.dart';
import '../domain/strategy.dart';
import '../domain/strategy_data_access.dart';
import '../domain/subtask_data_access.dart';
import 'add_box.dart';
import 'edit_goal_page.dart';
import 'edit_item_page.dart';
import 'edit_note_page.dart';
import 'edit_strategy_page.dart';
import 'item_list.dart';
import 'join_lists.dart';
import 'list_page.dart';
import 'message.dart';
import 'note_tile.dart';
import 'pin_button.dart';
import 'project_tile.dart';
import 'strategy_tile.dart';

/// One goal, with its strategies, projects and notes. Closes with an [EditResult]
/// if the goal was archived or deleted.
class GoalPage extends StatefulWidget {
  const GoalPage({
    super.key,
    required this.goal,
    required this.goals,
    required this.strategies,
    required this.projects,
    required this.subtasks,
    required this.notes,
    required this.shortlist,
    required this.today,
  });

  /// The goal as it was when the page was opened.
  final Goal goal;
  final GoalDataAccess goals;
  final StrategyDataAccess strategies;
  final ProjectDataAccess projects;
  final SubtaskDataAccess subtasks;
  final NoteDataAccess notes;
  final ShortlistDataAccess shortlist;
  final Day Function() today;

  @override
  State<GoalPage> createState() => _GoalPageState();
}

class _GoalPageState extends State<GoalPage> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  // Leaves out the null sent on deletion, so the title stays while closing.
  late final _goal = widget.goals
      .watchOne(widget.goal.id)
      .where((goal) => goal != null);
  late final _items = joinLists<Item>([
    widget.strategies
        .watchGoal(widget.goal.id)
        .map((strategies) => [...strategies.open, ...strategies.archived]),
    widget.projects.watchGoal(widget.goal.id),
    widget.notes
        .watchGoal(widget.goal.id)
        .map((notes) => [...notes.open, ...notes.archived]),
  ]);

  /// The open strategies, the projects, the open notes, then the archived
  /// strategies and notes.
  List<ItemSection<Item>> _sections(List<Item> items) {
    final [open, notes, archived] = sectionsWithNotes([
      for (final item in items)
        if (item is! Project) item,
    ]);
    final projects = titleOrder(items.whereType<Project>());
    return [
      open,
      (heading: 'Projects', folds: false, items: projects),
      notes,
      archived,
    ];
  }

  Future<void> _open(BuildContext context, Strategy strategy) => openStrategy(
    context,
    strategy,
    strategies: widget.strategies,
    shortlist: widget.shortlist,
    today: widget.today,
  );

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _goal,
    builder: (_, snapshot) => _page(snapshot.data ?? widget.goal),
  );

  Widget _page(Goal goal) => ListPage(
    title: goal.title,
    messengerKey: _messenger,
    actions: [
      AddNoteButton(
        place: (
          link: (type: LinkType.goal, id: goal.id),
          title: goal.title,
          archived: goal.archived,
        ),
        notes: widget.notes,
        goals: widget.goals,
        projects: widget.projects,
      ),
      PinButton(
        type: 'goal',
        id: goal.id,
        pinned: goal.pinned,
        items: widget.goals,
        messengerKey: _messenger,
      ),
      EditButton(
        type: 'goal',
        page: () => EditGoalPage(goal: goal, goals: widget.goals),
      ),
    ],
    list: (_) => ItemList<Item>(
      items: _items,
      failed: 'The strategies, projects and notes could not be loaded',
      empty: const Message(
        title: 'No open strategies',
        detail: 'Add a way to reach this goal below.',
      ),
      sections: _sections,
      row: (context, item) => switch (item) {
        final Strategy strategy => StrategyTile(
          strategy: strategy,
          today: widget.today(),
          onTap: () => _open(context, strategy),
        ),
        final Project project => ProjectTile(
          project: project,
          projects: widget.projects,
          subtasks: widget.subtasks,
          goals: widget.goals,
          notes: widget.notes,
          shortlist: widget.shortlist,
          today: widget.today,
        ),
        final Note note => NoteTile(
          note: note,
          today: widget.today(),
          marked: note.archived,
          onTap: () => openNote(
            context,
            note,
            notes: widget.notes,
            goals: widget.goals,
            projects: widget.projects,
          ),
        ),
        _ => throw ArgumentError.value(item),
      },
    ),
    box: (_) => AddBox(
      hint: 'Add a strategy',
      onAdd: (title) => widget.strategies.add(widget.goal.id, title),
    ),
  );
}
