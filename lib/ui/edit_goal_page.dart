import 'package:material_ui/material_ui.dart';

import '../domain/goal.dart';
import '../domain/goal_data_access.dart';
import 'edit_item_page.dart';

/// The edit page for a goal: title and snooze.
class EditGoalPage extends StatefulWidget {
  const EditGoalPage({super.key, required this.goal, required this.goals});

  final Goal goal;
  final GoalDataAccess goals;

  @override
  State<EditGoalPage> createState() => _EditGoalPageState();
}

class _EditGoalPageState extends State<EditGoalPage> {
  late var _snooze = widget.goal.snooze;

  @override
  Widget build(BuildContext context) => EditItemPage(
    type: 'goal',
    item: widget.goal,
    items: widget.goals,
    fieldsChanged: _snooze != widget.goal.snooze,
    onSave: (title) =>
        widget.goals.edit(widget.goal.id, title: title, snooze: _snooze),
    deleteWarning: goalDeleteWarning(widget.goal),
    fields: SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Snooze'),
      subtitle: const Text('Put this goal on hold'),
      value: _snooze,
      onChanged: (snooze) => setState(() => _snooze = snooze),
    ),
  );
}

/// Which strategies are deleted together with [goal], or null if it has none.
String? goalDeleteWarning(Goal goal) {
  final Goal(:openStrategies, :archivedStrategies) = goal;
  final count = openStrategies + archivedStrategies;
  if (count == 0) return null;
  final strategies = count == 1 ? 'strategy' : 'strategies';
  if (openStrategies == 0) {
    return 'This also deletes its $count archived $strategies.';
  }
  final included = archivedStrategies == 0 ? '' : ', archived ones included';
  return 'This also deletes its $count $strategies$included.';
}
