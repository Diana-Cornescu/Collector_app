import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/goal.dart';
import '../domain/goal_data_access.dart';
import '../domain/project.dart';
import '../domain/project_data_access.dart';
import '../domain/snoozable_item.dart';
import 'confirm.dart';
import 'edit_item_page.dart';
import 'item_fields.dart';
import 'snooze_switch.dart';

/// The edit page for a project: title, end date, goal and snooze.
class EditProjectPage extends StatefulWidget {
  const EditProjectPage({
    super.key,
    required this.project,
    required this.projects,
    required this.goals,
    required this.today,
  });

  final Project project;
  final ProjectDataAccess projects;
  final GoalDataAccess goals;
  final Day Function() today;

  @override
  State<EditProjectPage> createState() => _EditProjectPageState();
}

class _EditProjectPageState extends State<EditProjectPage> {
  late final _goals = widget.goals.watchOpen();
  late var _endDate = widget.project.endDate;
  late var _goalId = widget.project.goal?.id;
  late var _snooze = widget.project.snooze;

  bool get _changed =>
      _endDate != widget.project.endDate ||
      _goalId != widget.project.goal?.id ||
      _snooze != widget.project.snooze;

  @override
  Widget build(BuildContext context) => EditItemPage(
    type: 'project',
    item: widget.project,
    items: widget.projects,
    fieldsChanged: _changed,
    onSave: (title) => widget.projects.edit(
      widget.project.id,
      title: title,
      goalId: _goalId,
      endDate: _endDate,
      snooze: _snooze,
    ),
    deleteWarning: projectDeleteWarning(widget.project),
    fields: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Titled(
          title: 'End date',
          child: DayField(
            label: 'End date',
            day: _endDate,
            onChanged: (day) => setState(() => _endDate = day),
            today: widget.today,
          ),
        ),
        const SizedBox(height: 16),
        StreamBuilder(
          stream: _goals,
          builder: (_, snapshot) => _GoalPicker(
            goals: snapshot.data ?? const [],
            failed: snapshot.hasError,
            linked: widget.project.goal,
            onChanged: (goalId) => setState(() => _goalId = goalId),
          ),
        ),
        const SizedBox(height: 8),
        SnoozeSwitch(
          type: 'project',
          snooze: _snooze,
          onChanged: (snooze) => setState(() => _snooze = snooze),
        ),
      ],
    ),
  );
}

/// Offers no goal, the open [goals], and the [linked] goal if it is not one of
/// them.
class _GoalPicker extends StatelessWidget {
  const _GoalPicker({
    required this.goals,
    required this.failed,
    required this.linked,
    required this.onChanged,
  });

  final List<Goal> goals;

  /// Whether the goals could not be loaded.
  final bool failed;

  /// The goal the project has now.
  final LinkedGoal? linked;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String?>(
    initialValue: linked?.id,
    isExpanded: true,
    // Like the text in the title box.
    style: Theme.of(context).textTheme.bodyLarge,
    decoration: InputDecoration(
      labelText: 'Goal',
      border: const OutlineInputBorder(),
      errorText: failed ? 'Your goals could not be loaded' : null,
    ),
    items: [
      _option(null, 'None'),
      for (final goal in titleOrder(goals)) _option(goal.id, goal.title),
      if (linked case final linked?
          when !goals.any((goal) => goal.id == linked.id))
        _option(linked.id, describeGoal(linked)),
    ],
    onChanged: onChanged,
  );

  DropdownMenuItem<String?> _option(String? id, String text) =>
      DropdownMenuItem(
        value: id,
        child: Text(text, overflow: TextOverflow.ellipsis),
      );
}

/// The title of a project's goal, marked if it is archived.
String describeGoal(LinkedGoal goal) =>
    goal.archived ? '${goal.title} (archived)' : goal.title;

/// Which subtasks are deleted together with [project], and that its notes stay.
/// Null if it has neither.
String? projectDeleteWarning(Project project) => joinSentences([
  childrenDeleteWarning(
    open: project.openSubtasks,
    archived: project.archivedSubtasks,
    one: 'subtask',
    many: 'subtasks',
  ),
  notesStayNotice(project.linkedNotes),
]);
