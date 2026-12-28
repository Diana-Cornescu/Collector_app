import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/goal_data_access.dart';
import '../domain/note.dart';
import '../domain/note_data_access.dart';
import '../domain/project_data_access.dart';
import 'edit_note_page.dart';
import 'item_list.dart';
import 'list_page.dart';
import 'message.dart';
import 'note_tile.dart';
import 'open_page.dart';

/// Opens the miscellaneous notes.
class NotesButton extends StatelessWidget {
  const NotesButton({super.key, required this.page});

  final Widget Function() page;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Miscellaneous notes',
    icon: const Icon(Icons.sticky_note_2_outlined),
    onPressed: () => openPage<void>(context, page()),
  );
}

/// The notes that are not linked to anything, with the archived ones folded up
/// below them.
class NotesPage extends StatefulWidget {
  const NotesPage({
    super.key,
    required this.notes,
    required this.goals,
    required this.projects,
    required this.today,
  });

  final NoteDataAccess notes;
  final GoalDataAccess goals;
  final ProjectDataAccess projects;
  final Day Function() today;

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  late final _notes = widget.notes.watchMiscellaneous().map(
    (notes) => [...notes.open, ...notes.archived],
  );

  @override
  Widget build(BuildContext context) => ListPage(
    title: 'Miscellaneous notes',
    actions: [
      AddNoteButton(
        notes: widget.notes,
        goals: widget.goals,
        projects: widget.projects,
      ),
    ],
    list: (_) => ItemList<Note>(
      items: _notes,
      failed: 'Your notes could not be loaded',
      empty: const Message(
        title: 'No miscellaneous notes',
        detail:
            'Add one with the button at the top. Notes linked to a goal or '
            'project are on its own page.',
      ),
      sections: archivedSections,
      row: (context, note) => NoteTile(
        note: note,
        today: widget.today(),
        onTap: () => openNote(
          context,
          note,
          notes: widget.notes,
          goals: widget.goals,
          projects: widget.projects,
        ),
      ),
    ),
  );
}
