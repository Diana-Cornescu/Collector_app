import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/project.dart';
import '../domain/project_data_access.dart';
import 'add_box.dart';
import 'item_list.dart';
import 'list_page.dart';
import 'message.dart';
import 'project_tile.dart';

/// The active projects, with the snoozed ones below them.
class ProjectsPage extends StatefulWidget {
  const ProjectsPage({
    super.key,
    required this.projects,
    this.today = currentDay,
  });

  final ProjectDataAccess projects;

  /// The current date. Tests can pass their own.
  final Day Function() today;

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  late final _projects = widget.projects.watchOpen();

  @override
  Widget build(BuildContext context) => ListPage(
    title: 'Projects',
    list: (_) => ItemList<Project>(
      items: _projects,
      failed: 'Your projects could not be loaded',
      empty: const Message(
        title: 'You have no projects yet',
        detail: 'Add one below.',
      ),
      sections: snoozeSections,
      row: (_, project) => ProjectTile(project: project, today: widget.today()),
    ),
    box: (_) => AddBox(hint: 'Add a project', onAdd: widget.projects.add),
  );
}
