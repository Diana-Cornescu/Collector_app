import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/goal_data_access.dart';
import '../domain/note_data_access.dart';
import '../domain/project_data_access.dart';
import '../domain/settings_data_access.dart';
import '../domain/shortlist_data_access.dart';
import '../domain/todo_data_access.dart';
import 'capture_bar.dart';
import 'item_archive_page.dart';
import 'item_list.dart';
import 'list_page.dart';
import 'message.dart';
import 'notes_page.dart';
import 'settings_page.dart';
import 'task_tile.dart';

/// The open to-dos, with a box at the bottom to add more.
class InboxPage extends StatefulWidget {
  const InboxPage({
    super.key,
    required this.todos,
    required this.notes,
    required this.goals,
    required this.projects,
    required this.shortlist,
    required this.settings,
    this.today = currentDay,
  });

  final TodoDataAccess todos;
  final NoteDataAccess notes;

  /// What notes can be linked to.
  final GoalDataAccess goals;
  final ProjectDataAccess projects;
  final ShortlistDataAccess shortlist;
  final SettingsDataAccess settings;

  /// The current date. Tests can pass their own.
  final Day Function() today;

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  late final _inbox = widget.todos.watchInbox();

  Widget _archivePage() => ItemArchivePage(
    type: 'to-do',
    place: 'inbox',
    archive: widget.todos.watchArchive(),
    items: widget.todos,
    today: widget.today,
    emptyDetail: 'To-dos you tick off or archive appear here.',
    isDone: (todo) => todo.done,
  );

  Widget _notesPage() => NotesPage(
    notes: widget.notes,
    goals: widget.goals,
    projects: widget.projects,
    today: widget.today,
  );

  @override
  Widget build(BuildContext context) => ListPage(
    title: 'Inbox',
    actions: [
      NotesButton(page: _notesPage),
      ArchiveButton(page: _archivePage),
      SettingsButton(settings: widget.settings),
    ],
    list: (_) => ItemList(
      items: _inbox,
      failed: 'Your to-dos could not be loaded',
      empty: const Message(
        title: 'Your inbox is empty',
        detail: 'Add a to-do below.',
      ),
      row: (_, todo) => TaskTile(
        type: 'to-do',
        task: todo,
        tasks: widget.todos,
        shortlist: widget.shortlist,
        today: widget.today,
      ),
    ),
    box: (_) => CaptureBar(
      hint: 'Add a to-do',
      onAdd: widget.todos.add,
      today: widget.today,
    ),
  );
}
