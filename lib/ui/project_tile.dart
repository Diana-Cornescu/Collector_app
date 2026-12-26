import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/project.dart';
import 'item_fields.dart';

/// One project in a list: title, number of open subtasks, end date, and whether
/// a subtask is overdue.
class ProjectTile extends StatelessWidget {
  const ProjectTile({
    super.key,
    required this.project,
    required this.today,
    this.onTap,
  });

  final Project project;
  final Day today;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final red = TextStyle(color: Theme.of(context).colorScheme.error);
    final subtasks = describeOpen(
      project.openSubtasks,
      one: 'subtask',
      many: 'subtasks',
    );
    return ListTile(
      onTap: onTap,
      title: Text(project.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: switch (project.endDate) {
        null => Text(subtasks),
        final date => Text.rich(
          TextSpan(
            text: '$subtasks · ',
            children: [
              TextSpan(
                text: 'End date: ${describeDay(context, date, today: today)}',
                style: project.isPastEnd(today) ? red : null,
              ),
            ],
          ),
        ),
      },
      trailing: project.hasOverdueSubtask(today)
          ? Text('Subtask overdue', style: red)
          : null,
    );
  }
}
