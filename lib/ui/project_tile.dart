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
    required this.onTap,
  });

  final Project project;
  final Day today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
                text: describeEndDate(context, date, today: today),
                style: endDateStyle(context, project, today: today),
              ),
            ],
          ),
        ),
      },
      trailing: project.hasOverdueSubtask(today)
          ? Text(
              'Subtask overdue',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            )
          : null,
    );
  }
}

/// The end date of a project, such as "End date: Tomorrow".
String describeEndDate(BuildContext context, Day date, {required Day today}) =>
    'End date: ${describeDay(context, date, today: today)}';

/// Red if the end date has passed.
TextStyle? endDateStyle(
  BuildContext context,
  Project project, {
  required Day today,
}) => project.isPastEnd(today)
    ? TextStyle(color: Theme.of(context).colorScheme.error)
    : null;
