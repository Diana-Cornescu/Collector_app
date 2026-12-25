import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/item.dart';
import '../domain/todo.dart';
import '../domain/todo_data_access.dart';
import 'confirm.dart';
import 'message.dart';
import 'todo_fields.dart';

/// What happened to a to-do on the edit page, besides being edited.
enum EditOutcome { archived, deleted }

/// Changes, archives or deletes one to-do. Closes with an [EditOutcome], or
/// with null if the to-do is still where it was.
class EditTodoPage extends StatefulWidget {
  const EditTodoPage({
    super.key,
    required this.todo,
    required this.todos,
    required this.today,
  });

  final Todo todo;
  final TodoDataAccess todos;
  final Day Function() today;

  @override
  State<EditTodoPage> createState() => _EditTodoPageState();
}

class _EditTodoPageState extends State<EditTodoPage> {
  late final _title = TextEditingController(text: widget.todo.title);
  late var _priority = widget.todo.priority;
  late var _dueDate = widget.todo.dueDate;
  var _busy = false;

  bool get _hasTitle => cleanTitle(_title.text).isNotEmpty;

  bool get _changed =>
      cleanTitle(_title.text) != widget.todo.title ||
      _priority != widget.todo.priority ||
      _dueDate != widget.todo.dueDate;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  /// Runs [change], then closes the page with [outcome] if it worked.
  Future<void> _finish(
    BuildContext context,
    Future<void> Function() change, [
    EditOutcome? outcome,
  ]) async {
    if (_busy) return;
    setState(() => _busy = true);
    final worked = await tryToSave(ScaffoldMessenger.of(context), change);
    if (!mounted) return;
    setState(() => _busy = false);
    if (worked) Navigator.pop(this.context, outcome);
  }

  Future<void> _save(BuildContext context) => _finish(
    context,
    () => widget.todos.edit(
      widget.todo.id,
      title: _title.text,
      priority: _priority,
      dueDate: _dueDate,
    ),
  );

  Future<void> _archive(BuildContext context) async {
    if (_changed && !await _confirmDiscard()) return;
    if (!context.mounted) return;
    await _finish(
      context,
      () => widget.todos.archive(widget.todo.id),
      EditOutcome.archived,
    );
  }

  Future<void> _delete(BuildContext context) async {
    if (!await confirmDeleteTodo(context, widget.todo.title)) return;
    if (!context.mounted) return;
    await _finish(
      context,
      () => widget.todos.delete(widget.todo.id),
      EditOutcome.deleted,
    );
  }

  Future<bool> _confirmDiscard() => confirm(
    context,
    title: 'Discard your changes?',
    text: 'The changes you made to this to-do have not been saved.',
    action: 'Discard',
  );

  Future<void> _leave() async {
    if (await _confirmDiscard() && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_changed,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _leave();
    },
    // Its own messenger, so a message here does not follow you to the inbox.
    child: ScaffoldMessenger(child: Builder(builder: _page)),
  );

  Widget _page(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Edit to-do'),
      actions: [
        IconButton(
          tooltip: 'Archive',
          icon: const Icon(Icons.archive_outlined),
          onPressed: () => _archive(context),
        ),
        IconButton(
          tooltip: 'Delete',
          icon: const Icon(Icons.delete_outlined),
          onPressed: () => _delete(context),
        ),
      ],
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _title,
            minLines: 1,
            maxLines: null,
            // Not multiline, so Enter closes the keyboard.
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Title',
              border: const OutlineInputBorder(),
              errorText: _hasTitle ? null : 'A to-do needs a title',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FlagButton(
                priority: _priority,
                onChanged: (priority) => setState(() => _priority = priority),
              ),
              DueDateButton(
                dueDate: _dueDate,
                today: widget.today,
                onChanged: (dueDate) => setState(() => _dueDate = dueDate),
              ),
              if (_dueDate case final dueDate?)
                DueDateChip(
                  dueDate: dueDate,
                  today: widget.today(),
                  onRemoved: () => setState(() => _dueDate = null),
                ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _changed && _hasTitle && !_busy
                ? () => _save(context)
                : null,
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}
