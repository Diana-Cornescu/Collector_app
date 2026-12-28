import 'package:material_ui/material_ui.dart';

import '../domain/goal.dart';
import '../domain/goal_data_access.dart';
import '../domain/note.dart';
import '../domain/note_data_access.dart';
import '../domain/project.dart';
import '../domain/project_data_access.dart';
import '../domain/snoozable_item.dart';
import 'edit_item_page.dart';
import 'open_page.dart';

/// Opens the edit page of [note]. Archiving can be undone.
Future<void> openNote(
  BuildContext context,
  Note note, {
  required NoteDataAccess notes,
  required GoalDataAccess goals,
  required ProjectDataAccess projects,
}) => openEditPage(
  context,
  EditNotePage(note: note, notes: notes, goals: goals, projects: projects),
  undo: (_) => notes.putBack(note.id, undo: true),
);

/// Opens a page for writing a new note.
class AddNoteButton extends StatelessWidget {
  const AddNoteButton({
    super.key,
    this.place,
    required this.notes,
    required this.goals,
    required this.projects,
  });

  /// What the new note is linked to, until something else is chosen.
  final LinkedPlace? place;
  final NoteDataAccess notes;
  final GoalDataAccess goals;
  final ProjectDataAccess projects;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Add note',
    icon: const Icon(Icons.note_add_outlined),
    onPressed: () => openPage<EditResult>(
      context,
      EditNotePage(
        place: place,
        notes: notes,
        goals: goals,
        projects: projects,
      ),
    ),
  );
}

/// The page for one note: title, text and link. Without a [note], it adds one
/// that is linked to [place] at first.
class EditNotePage extends StatefulWidget {
  const EditNotePage({
    super.key,
    this.note,
    this.place,
    required this.notes,
    required this.goals,
    required this.projects,
  });

  final Note? note;
  final LinkedPlace? place;
  final NoteDataAccess notes;
  final GoalDataAccess goals;
  final ProjectDataAccess projects;

  @override
  State<EditNotePage> createState() => _EditNotePageState();
}

class _EditNotePageState extends State<EditNotePage> {
  late final _content = TextEditingController(text: widget.note?.content);
  late final _place = widget.note == null ? widget.place : widget.note!.place;
  late var _link = _place?.link;

  bool get _hasContent => cleanContent(_content.text).isNotEmpty;

  /// The link of a new note does not count, because it is lost without a note.
  bool get _changed => switch (widget.note) {
    null => _hasContent,
    final note =>
      cleanContent(_content.text) != note.content || _link != _place?.link,
  };

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  Future<void> _save(String title) => switch (widget.note) {
    null => widget.notes.add(title: title, content: _content.text, link: _link),
    final note => widget.notes.edit(
      note.id,
      title: title,
      content: _content.text,
      link: _link,
    ),
  };

  @override
  Widget build(BuildContext context) => EditItemPage(
    type: 'note',
    item: widget.note,
    items: widget.notes,
    titleOptional: true,
    fieldsSuffice: _hasContent,
    fieldsChanged: _changed,
    onSave: _save,
    fields: Column(
      children: [
        const SizedBox(height: 8),
        TextField(
          controller: _content,
          autofocus: widget.note == null,
          minLines: 8,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Text',
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        _LinkPicker(
          goals: widget.goals,
          projects: widget.projects,
          linked: _place,
          onChanged: (link) => setState(() => _link = link),
        ),
      ],
    ),
  );
}

/// Offers no link, the open goals and projects, and the [linked] one if it is
/// not one of them.
class _LinkPicker extends StatefulWidget {
  const _LinkPicker({
    required this.goals,
    required this.projects,
    required this.linked,
    required this.onChanged,
  });

  final GoalDataAccess goals;
  final ProjectDataAccess projects;

  /// What the note is linked to now.
  final LinkedPlace? linked;
  final ValueChanged<NoteLink?> onChanged;

  @override
  State<_LinkPicker> createState() => _LinkPickerState();
}

class _LinkPickerState extends State<_LinkPicker> {
  late final _goals = widget.goals.watchOpen();
  late final _projects = widget.projects.watchOpen();

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _goals,
    builder: (_, goals) => StreamBuilder(
      stream: _projects,
      builder: (context, projects) => _picker(
        context,
        goals: goals.data ?? const [],
        projects: projects.data ?? const [],
        failed: goals.hasError || projects.hasError,
      ),
    ),
  );

  Widget _picker(
    BuildContext context, {
    required List<Goal> goals,
    required List<Project> projects,
    required bool failed,
  }) {
    final options = <NoteLink?, String>{
      null: 'None',
      for (final goal in titleOrder(goals))
        (type: LinkType.goal, id: goal.id): 'Goal: ${goal.title}',
      for (final project in titleOrder(projects))
        (type: LinkType.project, id: project.id): 'Project: ${project.title}',
    };
    if (widget.linked case (:final link, :final title, :final archived)) {
      final type = switch (link.type) {
        LinkType.goal => 'Goal',
        LinkType.project => 'Project',
      };
      options.putIfAbsent(
        link,
        () => '$type: $title${archived ? ' (archived)' : ''}',
      );
    }
    return DropdownButtonFormField<NoteLink?>(
      initialValue: widget.linked?.link,
      isExpanded: true,
      // Like the text in the title box.
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: 'Linked to',
        border: const OutlineInputBorder(),
        errorText: failed ? 'Some goals or projects could not be loaded' : null,
      ),
      items: [
        for (final MapEntry(:key, :value) in options.entries)
          DropdownMenuItem(
            value: key,
            child: Text(value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: widget.onChanged,
    );
  }
}
