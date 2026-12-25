import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/goal.dart';
import '../domain/strategy.dart';
import '../domain/strategy_data_access.dart';
import 'add_box.dart';
import 'edit_item_page.dart';
import 'edit_strategy_page.dart';
import 'item_list.dart';
import 'list_page.dart';
import 'message.dart';
import 'strategy_tile.dart';

/// One goal, with its strategies.
class GoalPage extends StatefulWidget {
  const GoalPage({
    super.key,
    required this.goal,
    required this.strategies,
    required this.today,
  });

  final Goal goal;
  final StrategyDataAccess strategies;
  final Day Function() today;

  @override
  State<GoalPage> createState() => _GoalPageState();
}

class _GoalPageState extends State<GoalPage> {
  late final _strategies = widget.strategies
      .watchGoal(widget.goal.id)
      .map((strategies) => strategies.open);

  Future<void> _open(BuildContext context, Strategy strategy) => openEditPage(
    context,
    EditStrategyPage(
      strategy: strategy,
      strategies: widget.strategies,
      today: widget.today,
    ),
    item: strategy,
    undo: () => widget.strategies.putBack(strategy.id, status: strategy.status),
  );

  @override
  Widget build(BuildContext context) => ListPage(
    title: widget.goal.title,
    list: (_) => ItemList(
      items: _strategies,
      failed: 'The strategies could not be loaded',
      empty: const Message(
        title: 'No open strategies',
        detail: 'Add a way to reach this goal below.',
      ),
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
