import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/goal_data_access.dart';
import '../domain/project.dart';
import '../domain/project_data_access.dart';
import '../domain/subtask_data_access.dart';
import 'add_box.dart';
import 'edit_item_page.dart';
import 'edit_project_page.dart';
import 'item_archive_page.dart';
import 'item_list.dart';
import 'list_page.dart';
import 'message.dart';
import 'project_page.dart';
import 'project_tile.dart';

/// The active projects, with the snoozed ones below them.
class ProjectsPage extends StatefulWidget {
  const ProjectsPage({
    super.key,
    required this.projects,
    required this.subtasks,
    required this.goals,
    this.today = currentDay,
  });

  final ProjectDataAccess projects;
  final SubtaskDataAccess subtasks;
  final GoalDataAccess goals;

  /// The current date. Tests can pass their own.
  final Day Function() today;

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  late final _projects = widget.projects.watchOpen();

  Future<void> _open(BuildContext context, Project project) => openEditPage(
    context,
    ProjectPage(
      project: project,
      projects: widget.projects,
      subtasks: widget.subtasks,
      goals: widget.goals,
      today: widget.today,
    ),
    undo: () => widget.projects.putBack(project.id),
  );

  Widget _archivePage() => ItemArchivePage(
    type: 'project',
    place: 'projects',
    archive: widget.projects.watchArchive(),
    items: widget.projects,
    today: widget.today,
    emptyDetail: 'Projects you archive appear here.',
    deleteWarning: projectDeleteWarning,
  );

  @override
  Widget build(BuildContext context) => ListPage(
    title: 'Projects',
    actions: [ArchiveButton(page: _archivePage)],
    list: (_) => ItemList<Project>(
      items: _projects,
      failed: 'Your projects could not be loaded',
      empty: const Message(
        title: 'You have no projects yet',
        detail: 'Add one below.',
      ),
      sections: snoozeSections,
      row: (context, project) => ProjectTile(
        project: project,
        today: widget.today(),
        onTap: () => _open(context, project),
      ),
    ),
    box: (_) => AddBox(hint: 'Add a project', onAdd: widget.projects.add),
  );
}
