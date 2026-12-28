import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/goal_data_access.dart';
import '../domain/item.dart';
import '../domain/note.dart';
import '../domain/note_data_access.dart';
import '../domain/project.dart';
import '../domain/project_data_access.dart';
import '../domain/shortlist_data_access.dart';
import '../domain/subtask.dart';
import '../domain/subtask_data_access.dart';
import 'capture_bar.dart';
import 'edit_item_page.dart';
import 'edit_note_page.dart';
import 'edit_project_page.dart';
import 'item_list.dart';
import 'join_lists.dart';
import 'list_page.dart';
import 'message.dart';
import 'note_tile.dart';
import 'pin_button.dart';
import 'project_tile.dart';
import 'task_tile.dart';

/// One project, with its subtasks and notes. Closes with an [EditResult] if the
/// project was archived or deleted.
class ProjectPage extends StatefulWidget {
  const ProjectPage({
    super.key,
    required this.project,
    required this.projects,
    required this.subtasks,
    required this.goals,
    required this.notes,
    required this.shortlist,
    required this.today,
  });

  /// The project as it was when the page was opened.
  final Project project;
  final ProjectDataAccess projects;
  final SubtaskDataAccess subtasks;
  final GoalDataAccess goals;
  final NoteDataAccess notes;
  final ShortlistDataAccess shortlist;
  final Day Function() today;

  @override
  State<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends State<ProjectPage> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  // Leaves out the null sent on deletion, so the title stays while closing.
  late final _project = widget.projects
      .watchOne(widget.project.id)
      .where((project) => project != null);
  late final _items = joinLists<Item>([
    widget.subtasks
        .watchProject(widget.project.id)
        .map((subtasks) => [...subtasks.open, ...subtasks.archived]),
    widget.notes
        .watchProject(widget.project.id)
        .map((notes) => [...notes.open, ...notes.archived]),
  ]);

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _project,
    builder: (_, snapshot) => _page(snapshot.data ?? widget.project),
  );

  Widget _page(Project project) => ListPage(
    title: project.title,
    messengerKey: _messenger,
    actions: [
      AddNoteButton(
        place: (
          link: (type: LinkType.project, id: project.id),
          title: project.title,
          archived: project.archived,
        ),
        notes: widget.notes,
        goals: widget.goals,
        projects: widget.projects,
      ),
      PinButton(
        type: 'project',
        id: project.id,
        pinned: project.pinned,
        items: widget.projects,
        messengerKey: _messenger,
      ),
      EditButton(
        type: 'project',
        page: () => EditProjectPage(
          project: project,
          projects: widget.projects,
          goals: widget.goals,
          today: widget.today,
        ),
      ),
    ],
    list: (_) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Details(project: project, today: widget.today()),
        Expanded(
          child: ItemList<Item>(
            items: _items,
            failed: 'The subtasks and notes could not be loaded',
            empty: const Message(
              title: 'No open subtasks',
              detail: 'Add a step of this project below.',
            ),
            sections: sectionsWithNotes,
            row: (context, item) => switch (item) {
              final Subtask subtask => TaskTile(
                type: 'subtask',
                task: subtask,
                tasks: widget.subtasks,
                shortlist: widget.shortlist,
                today: widget.today,
              ),
              final Note note => NoteTile(
                note: note,
                today: widget.today(),
                marked: note.archived,
                onTap: () => openNote(
                  context,
                  note,
                  notes: widget.notes,
                  goals: widget.goals,
                  projects: widget.projects,
                ),
              ),
              _ => throw ArgumentError.value(item),
            },
          ),
        ),
      ],
    ),
    box: (_) => CaptureBar(
      hint: 'Add a subtask',
      onAdd: (title, {required priority, required dueDate}) => widget.subtasks
          .add(project.id, title, priority: priority, dueDate: dueDate),
      today: widget.today,
    ),
  );
}

/// The end date and goal of a project, if it has them.
class _Details extends StatelessWidget {
  const _Details({required this.project, required this.today});

  final Project project;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final Project(:goal, :endDate) = project;
    if (goal == null && endDate == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          if (endDate != null)
            Text(
              describeEndDate(context, endDate, today: today),
              style: endDateStyle(context, project, today: today),
            ),
          if (goal != null)
            Text(
              'Goal: ${describeGoal(goal)}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}
