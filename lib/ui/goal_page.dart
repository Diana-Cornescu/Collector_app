import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/goal.dart';
import '../domain/goal_data_access.dart';
import '../domain/strategy.dart';
import '../domain/strategy_data_access.dart';
import 'add_box.dart';
import 'edit_goal_page.dart';
import 'edit_item_page.dart';
import 'edit_strategy_page.dart';
import 'item_list.dart';
import 'list_page.dart';
import 'message.dart';
import 'open_page.dart';
import 'strategy_tile.dart';

/// One goal, with its strategies. Closes with an [EditResult] if the goal was
/// archived or deleted.
class GoalPage extends StatefulWidget {
  const GoalPage({
    super.key,
    required this.goal,
    required this.goals,
    required this.strategies,
    required this.today,
  });

  /// The goal as it was when the page was opened.
  final Goal goal;
  final GoalDataAccess goals;
  final StrategyDataAccess strategies;
  final Day Function() today;

  @override
  State<GoalPage> createState() => _GoalPageState();
}

class _GoalPageState extends State<GoalPage> {
  // Leaves out the null sent on deletion, so the title stays while closing.
  late final _goal = widget.goals
      .watchOne(widget.goal.id)
      .where((goal) => goal != null);
  late final _strategies = widget.strategies
      .watchGoal(widget.goal.id)
      .map((strategies) => [...strategies.open, ...strategies.archived]);

  List<ItemSection<Strategy>> _sections(List<Strategy> strategies) => [
    (
      heading: null,
      folds: false,
      items: [
        for (final strategy in strategies)
          if (!strategy.archived) strategy,
      ],
    ),
    (
      heading: 'Archived',
      folds: true,
      items: [
        for (final strategy in strategies)
          if (strategy.archived) strategy,
      ],
    ),
  ];

  Future<void> _edit(Goal goal) async {
    final result = await openPage<EditResult>(
      context,
      EditGoalPage(goal: goal, goals: widget.goals),
    );
    if (result != null && mounted) Navigator.pop(context, result);
  }

  Future<void> _open(BuildContext context, Strategy strategy) => openEditPage(
    context,
    EditStrategyPage(
      strategy: strategy,
      strategies: widget.strategies,
      today: widget.today,
    ),
    undo: () => widget.strategies.putBack(strategy.id, status: strategy.status),
  );

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _goal,
    builder: (_, snapshot) => _page(snapshot.data ?? widget.goal),
  );

  Widget _page(Goal goal) => ListPage(
    title: goal.title,
    actions: [
      IconButton(
        tooltip: 'Edit goal',
        icon: const Icon(Icons.edit_outlined),
        onPressed: () => _edit(goal),
      ),
    ],
    list: (_) => ItemList(
      items: _strategies,
      failed: 'The strategies could not be loaded',
      empty: const Message(
        title: 'No open strategies',
        detail: 'Add a way to reach this goal below.',
      ),
      sections: _sections,
      row: (context, strategy) => StrategyTile(
        strategy: strategy,
        today: widget.today(),
        onTap: () => _open(context, strategy),
      ),
    ),
    box: (_) => AddBox(
      hint: 'Add a strategy',
      onAdd: (title) => widget.strategies.add(widget.goal.id, title),
    ),
  );
}
