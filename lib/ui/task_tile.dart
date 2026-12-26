import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import '../domain/task.dart';
import 'edit_item_page.dart';
import 'edit_task_page.dart';
import 'item_fields.dart';
import 'message.dart';

/// One open task in a list: a checkbox to tick it off, title, due date and
/// flags. Tapping it opens its edit page.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.type,
    required this.task,
    required this.tasks,
    required this.today,
  });

  /// What the task is, such as "to-do".
  final String type;
  final Task task;
  final TaskDataAccess tasks;
  final Day Function() today;

  Future<void> _tick(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ticked = await tryToSave(messenger, () => tasks.tick(task.id));
    if (!ticked || !messenger.mounted) return;
    showUndo(messenger, 'Done: ${task.title}', _putBack);
  }

  Future<void> _putBack() => tasks.putBack(task.id);

  Future<void> _open(BuildContext context) => openEditPage(
    context,
    EditTaskPage(type: type, task: task, tasks: tasks, today: today),
    undo: _putBack,
  );

  @override
  Widget build(BuildContext context) {
    final today = this.today();
    final overdue = task.isOverdue(today);
    return ListTile(
      onTap: () => _open(context),
      leading: Checkbox(
        value: task.done,
        semanticLabel: 'Mark as done',
        onChanged: (_) => _tick(context),
      ),
      title: Text(task.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: switch (task.dueDate) {
        null => null,
        final date => Text(
          describeDay(context, date, today: today),
          semanticsLabel:
              '${overdue ? 'Overdue' : 'Due'} '
              '${describeDay(context, date, today: today)}',
          style: overdue
              ? TextStyle(color: Theme.of(context).colorScheme.error)
              : null,
        ),
      },
      trailing: task.priority == Priority.none ? null : Flags(task.priority),
    );
  }
}
