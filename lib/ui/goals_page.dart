import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/goal.dart';
import '../domain/goal_data_access.dart';
import '../domain/strategy_data_access.dart';
import 'add_box.dart';
import 'edit_item_page.dart';
import 'goal_page.dart';
import 'goal_tile.dart';
import 'item_list.dart';
import 'list_page.dart';
import 'message.dart';

/// The active goals, with the snoozed ones below them.
class GoalsPage extends StatefulWidget {
  const GoalsPage({
    super.key,
    required this.goals,
    required this.strategies,
    this.today = currentDay,
  });

  final GoalDataAccess goals;
  final StrategyDataAccess strategies;

  /// The current date. Tests can pass their own.
  final Day Function() today;

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  late final _goals = widget.goals.watchOpen();

  List<ItemSection<Goal>> _sections(List<Goal> goals) {
    final (:active, :snoozed) = goalOrder(goals);
    return [
      (heading: null, items: active),
      (heading: 'Snoozed', items: snoozed),
    ];
  }

  Future<void> _open(BuildContext context, Goal goal) => openEditPage(
    context,
    GoalPage(
      goal: goal,
      goals: widget.goals,
      strategies: widget.strategies,
      today: widget.today,
    ),
    undo: () => widget.goals.putBack(goal.id),
  );

  @override
  Widget build(BuildContext context) => ListPage(
    title: 'Goals',
    list: (_) => ItemList(
      items: _goals,
      failed: 'Your goals could not be loaded',
      empty: const Message(
        title: 'You have no goals yet',
        detail: 'Add one below.',
      ),
      sections: _sections,
      row: (context, goal) => GoalTile(
        goal: goal,
        today: widget.today(),
        onTap: () => _open(context, goal),
      ),
    ),
    box: (_) => AddBox(hint: 'Add a goal', onAdd: widget.goals.add),
  );
}
