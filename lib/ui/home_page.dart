import 'package:material_ui/material_ui.dart';

import '../domain/draft_capture.dart';
import '../domain/goal_data_access.dart';
import '../domain/strategy_data_access.dart';
import '../domain/todo_data_access.dart';
import 'goals_page.dart';
import 'inbox_page.dart';

/// The tabs at the bottom of the app and the page of the chosen one.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.todos,
    required this.drafts,
    required this.goals,
    required this.strategies,
  });

  final TodoDataAccess todos;
  final DraftCaptureDataAccess drafts;
  final GoalDataAccess goals;
  final StrategyDataAccess strategies;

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
        InboxPage(todos: widget.todos, drafts: widget.drafts),
        GoalsPage(goals: widget.goals, strategies: widget.strategies),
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
      ],
    ),
  );
}
