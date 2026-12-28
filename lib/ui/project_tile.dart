import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/goal_data_access.dart';
import '../domain/note_data_access.dart';
import '../domain/project.dart';
import '../domain/project_data_access.dart';
import '../domain/shortlist_data_access.dart';
import '../domain/subtask_data_access.dart';
import 'edit_item_page.dart';
import 'item_fields.dart';
import 'project_page.dart';

/// One project in a list: title, number of open subtasks, end date, whether a
/// subtask is overdue, and whether it is pinned.
class ProjectTile extends StatelessWidget {
  const ProjectTile({
    super.key,
    required this.project,
    required this.projects,
    required this.subtasks,
    required this.goals,
    required this.notes,
    required this.shortlist,
    required this.today,
  });

  final Project project;
  final ProjectDataAccess projects;
  final SubtaskDataAccess subtasks;
  final GoalDataAccess goals;
  final NoteDataAccess notes;
  final ShortlistDataAccess shortlist;
  final Day Function() today;

  Future<void> _open(BuildContext context) => openEditPage(
    context,
    ProjectPage(
      project: project,
      projects: projects,
      subtasks: subtasks,
      goals: goals,
      notes: notes,
      shortlist: shortlist,
      today: today,
    ),
    undo: (result) =>
        projects.putBack(project.id, undo: true, pinned: result.pinned),
  );

  @override
  Widget build(BuildContext context) {
    final today = this.today();
    final subtasks = describeOpen(
      project.openSubtasks,
      one: 'subtask',
      many: 'subtasks',
    );
    return ListTile(
      onTap: () => _open(context),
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
      trailing: rowEnd(
        project.hasOverdueSubtask(today)
            ? Text(
                'Subtask overdue',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              )
            : null,
        pinned: project.pinned,
      ),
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
