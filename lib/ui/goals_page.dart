import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/goal.dart';
import '../domain/goal_data_access.dart';
import '../domain/note_data_access.dart';
import '../domain/project_data_access.dart';
import '../domain/settings_data_access.dart';
import '../domain/shortlist_data_access.dart';
import '../domain/strategy_data_access.dart';
import '../domain/subtask_data_access.dart';
import 'add_box.dart';
import 'edit_goal_page.dart';
import 'edit_item_page.dart';
import 'goal_page.dart';
import 'goal_tile.dart';
import 'item_archive_page.dart';
import 'item_list.dart';
import 'list_page.dart';
import 'message.dart';
import 'settings_page.dart';

/// The active goals, with the snoozed ones below them.
class GoalsPage extends StatefulWidget {
  const GoalsPage({
    super.key,
    required this.goals,
    required this.strategies,
    required this.projects,
    required this.subtasks,
    required this.notes,
    required this.shortlist,
    required this.settings,
    this.today = currentDay,
  });

  final GoalDataAccess goals;
  final StrategyDataAccess strategies;
  final ProjectDataAccess projects;
  final SubtaskDataAccess subtasks;
  final NoteDataAccess notes;
  final ShortlistDataAccess shortlist;
  final SettingsDataAccess settings;

  /// The current date. Tests can pass their own.
  final Day Function() today;

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  late final _goals = widget.goals.watchOpen();

  Future<void> _open(BuildContext context, Goal goal) => openEditPage(
    context,
    GoalPage(
      goal: goal,
      goals: widget.goals,
      strategies: widget.strategies,
      projects: widget.projects,
      subtasks: widget.subtasks,
      notes: widget.notes,
      shortlist: widget.shortlist,
      today: widget.today,
    ),
    undo: (result) =>
        widget.goals.putBack(goal.id, undo: true, pinned: result.pinned),
  );

  Widget _archivePage() => ItemArchivePage(
    type: 'goal',
    place: 'goals',
    archive: widget.goals.watchArchive(),
    items: widget.goals,
    today: widget.today,
    emptyDetail: 'Goals you archive appear here.',
    deleteWarning: goalDeleteWarning,
  );

  @override
  Widget build(BuildContext context) => ListPage(
    title: 'Goals',
    actions: [
      ArchiveButton(page: _archivePage),
      SettingsButton(settings: widget.settings),
    ],
    list: (_) => ItemList<Goal>(
      items: _goals,
      failed: 'Your goals could not be loaded',
      empty: const Message(
        title: 'You have no goals yet',
        detail: 'Add one below.',
      ),
      sections: snoozeSections,
      row: (context, goal) => GoalTile(
        goal: goal,
        today: widget.today(),
        onTap: () => _open(context, goal),
      ),
    ),
    box: (_) => AddBox(hint: 'Add a goal', onAdd: widget.goals.add),
  );
}
