import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/goal_data_access.dart';
import '../domain/note_data_access.dart';
import '../domain/project.dart';
import '../domain/project_data_access.dart';
import '../domain/settings_data_access.dart';
import '../domain/shortlist_data_access.dart';
import '../domain/subtask_data_access.dart';
import 'add_box.dart';
import 'edit_project_page.dart';
import 'item_archive_page.dart';
import 'item_list.dart';
import 'list_page.dart';
import 'message.dart';
import 'project_tile.dart';
import 'settings_page.dart';

/// The active projects, with the snoozed ones below them.
class ProjectsPage extends StatefulWidget {
  const ProjectsPage({
    super.key,
    required this.projects,
    required this.subtasks,
    required this.goals,
    required this.notes,
    required this.shortlist,
    required this.settings,
    this.today = currentDay,
  });

  final ProjectDataAccess projects;
  final SubtaskDataAccess subtasks;
  final GoalDataAccess goals;
  final NoteDataAccess notes;
  final ShortlistDataAccess shortlist;
  final SettingsDataAccess settings;

  /// The current date. Tests can pass their own.
  final Day Function() today;

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  late final _projects = widget.projects.watchOpen();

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
    actions: [
      ArchiveButton(page: _archivePage),
      SettingsButton(settings: widget.settings),
    ],
    list: (_) => ItemList<Project>(
      items: _projects,
      failed: 'Your projects could not be loaded',
      empty: const Message(
        title: 'You have no projects yet',
        detail: 'Add one below.',
      ),
      sections: snoozeSections,
      row: (_, project) => ProjectTile(
        project: project,
        projects: widget.projects,
        subtasks: widget.subtasks,
        goals: widget.goals,
        notes: widget.notes,
        shortlist: widget.shortlist,
        today: widget.today,
      ),
    ),
    box: (_) => AddBox(hint: 'Add a project', onAdd: widget.projects.add),
  );
}
