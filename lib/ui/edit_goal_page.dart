import 'package:material_ui/material_ui.dart';

import '../domain/goal.dart';
import '../domain/goal_data_access.dart';
import 'confirm.dart';
import 'edit_item_page.dart';
import 'snooze_switch.dart';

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
    fields: SnoozeSwitch(
      type: 'goal',
      snooze: _snooze,
      onChanged: (snooze) => setState(() => _snooze = snooze),
    ),
  );
}

/// Which strategies are deleted together with [goal], and that its projects and
/// notes stay. Null if it has none of them.
String? goalDeleteWarning(Goal goal) {
  final strategies = childrenDeleteWarning(
    open: goal.openStrategies,
    archived: goal.archivedStrategies,
    one: 'strategy',
    many: 'strategies',
  );
  final projects = switch (goal.linkedProjects) {
    0 => null,
    1 => 'Its project stays, without a goal.',
    final count => 'Its $count projects stay, without a goal.',
  };
  return joinSentences([
    strategies,
    projects,
    notesStayNotice(goal.linkedNotes),
  ]);
}
