import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../domain/goal_data_access.dart';
import '../domain/note_data_access.dart';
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
import 'shortlist_page.dart';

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
    required this.notes,
    required this.shortlist,
    required this.settings,
  });

  final TodoDataAccess todos;
  final GoalDataAccess goals;
  final StrategyDataAccess strategies;
  final ProjectDataAccess projects;
  final SubtaskDataAccess subtasks;
  final RoutineDataAccess routines;
  final NoteDataAccess notes;
  final ShortlistDataAccess shortlist;
  final SettingsDataAccess settings;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// The app opens on the shortlist, which is the last tab.
  var _tab = 4;

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    unawaited(_cleanUp());
    _lifecycle = AppLifecycleListener(onResume: _cleanUp);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Forgets what dropped off the shortlist. Nothing to tell the user if it
  /// fails: those items are not shown anyway, and the next time tries again.
  Future<void> _cleanUp() async {
    try {
      await widget.shortlist.cleanUp();
    } catch (error, stack) {
      debugPrint('$error\n$stack');
    }
  }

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
        GoalsPage(
          goals: widget.goals,
          strategies: widget.strategies,
          projects: widget.projects,
          subtasks: widget.subtasks,
          notes: widget.notes,
          shortlist: widget.shortlist,
          settings: widget.settings,
        ),
        ProjectsPage(
          projects: widget.projects,
          subtasks: widget.subtasks,
          goals: widget.goals,
          notes: widget.notes,
          shortlist: widget.shortlist,
          settings: widget.settings,
        ),
        RoutinesPage(
          routines: widget.routines,
          shortlist: widget.shortlist,
          settings: widget.settings,
        ),
        InboxPage(
          todos: widget.todos,
          notes: widget.notes,
          goals: widget.goals,
          projects: widget.projects,
          shortlist: widget.shortlist,
          settings: widget.settings,
        ),
        ShortlistPage(
          shortlist: widget.shortlist,
          todos: widget.todos,
          strategies: widget.strategies,
          subtasks: widget.subtasks,
          routines: widget.routines,
          settings: widget.settings,
        ),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: _open,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.track_changes), label: 'Goals'),
        NavigationDestination(
          icon: Icon(Icons.folder_outlined),
          selectedIcon: Icon(Icons.folder),
          label: 'Projects',
        ),
        NavigationDestination(icon: Icon(Icons.repeat), label: 'Routines'),
        NavigationDestination(
          icon: Icon(Icons.inbox_outlined),
          selectedIcon: Icon(Icons.inbox),
          label: 'Inbox',
        ),
        NavigationDestination(
          icon: Icon(Icons.star_outline),
          selectedIcon: Icon(Icons.star),
          label: 'Shortlist',
        ),
      ],
    ),
  );
}
