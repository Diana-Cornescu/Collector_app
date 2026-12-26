import 'package:material_ui/material_ui.dart';

import '../domain/goal_data_access.dart';
import '../domain/project_data_access.dart';
import '../domain/routine_data_access.dart';
import '../domain/settings_data_access.dart';
import '../domain/shortlist_data_access.dart';
import '../domain/strategy_data_access.dart';
import '../domain/subtask_data_access.dart';
import '../domain/todo_data_access.dart';
import 'goals_page.dart';
import 'inbox_page.dart';
import 'projects_page.dart';
import 'routines_page.dart';

/// The tabs at the bottom of the app and the page of the chosen one.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.todos,
    required this.goals,
    required this.strategies,
    required this.projects,
    required this.subtasks,
    required this.routines,
    required this.shortlist,
    required this.settings,
  });

  final TodoDataAccess todos;
  final GoalDataAccess goals;
  final StrategyDataAccess strategies;
  final ProjectDataAccess projects;
  final SubtaskDataAccess subtasks;
  final RoutineDataAccess routines;
  final ShortlistDataAccess shortlist;
  final SettingsDataAccess settings;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  var _tab = 0;

  void _open(int tab) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    // Keeps every page loaded, so switching does not lose anything.
    body: IndexedStack(
      index: _tab,
      children: [
        InboxPage(
          todos: widget.todos,
          shortlist: widget.shortlist,
          settings: widget.settings,
        ),
        GoalsPage(
          goals: widget.goals,
          strategies: widget.strategies,
          projects: widget.projects,
          subtasks: widget.subtasks,
          shortlist: widget.shortlist,
          settings: widget.settings,
        ),
        ProjectsPage(
          projects: widget.projects,
          subtasks: widget.subtasks,
          goals: widget.goals,
          shortlist: widget.shortlist,
          settings: widget.settings,
        ),
        RoutinesPage(
          routines: widget.routines,
          shortlist: widget.shortlist,
          settings: widget.settings,
        ),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: _open,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.inbox_outlined),
          selectedIcon: Icon(Icons.inbox),
          label: 'Inbox',
        ),
        NavigationDestination(icon: Icon(Icons.track_changes), label: 'Goals'),
        NavigationDestination(
          icon: Icon(Icons.folder_outlined),
          selectedIcon: Icon(Icons.folder),
          label: 'Projects',
        ),
        NavigationDestination(icon: Icon(Icons.repeat), label: 'Routines'),
      ],
    ),
  );
}
