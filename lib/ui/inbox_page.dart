import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/draft_capture.dart';
import '../domain/todo.dart';
import '../domain/todo_data_access.dart';
import 'capture_bar.dart';
import 'edit_item_page.dart';
import 'edit_todo_page.dart';
import 'item_archive_page.dart';
import 'item_list.dart';
import 'list_page.dart';
import 'message.dart';
import 'open_page.dart';
import 'todo_tile.dart';

/// The open to-dos, with a box at the bottom to add more.
class InboxPage extends StatefulWidget {
  const InboxPage({
    super.key,
    required this.todos,
    required this.drafts,
    this.today = currentDay,
  });

  final TodoDataAccess todos;
  final DraftCaptureDataAccess drafts;

  /// The current date. Tests can pass their own.
  final Day Function() today;

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  late final _inbox = widget.todos.watchInbox();

  Future<void> _tick(BuildContext context, Todo todo) async {
    final messenger = ScaffoldMessenger.of(context);
    final ticked = await tryToSave(messenger, () => widget.todos.tick(todo.id));
    if (!ticked || !messenger.mounted) return;
    showUndo(messenger, 'Done: ${todo.title}', () => _putBack(todo));
  }

  Future<void> _putBack(Todo todo) => widget.todos.putBack(todo.id);

  Future<void> _open(BuildContext context, Todo todo) => openEditPage(
    context,
    EditTodoPage(todo: todo, todos: widget.todos, today: widget.today),
    item: todo,
    undo: () => _putBack(todo),
  );

  void _openArchive() => openPage<void>(
    context,
    ItemArchivePage(
      type: 'to-do',
      place: 'inbox',
      archive: widget.todos.watchArchive(),
      items: widget.todos,
      today: widget.today,
      emptyDetail: 'To-dos you tick off or archive appear here.',
      isDone: (todo) => todo.done,
    ),
  );

  @override
  Widget build(BuildContext context) => ListPage(
    title: 'Inbox',
    actions: [
      IconButton(
        tooltip: 'Open archive',
        icon: const Icon(Icons.inventory_2_outlined),
        onPressed: _openArchive,
      ),
    ],
    list: (_) => ItemList(
      items: _inbox,
      failed: 'Your to-dos could not be loaded',
      empty: const Message(
        title: 'Your inbox is empty',
        detail: 'Add a to-do below.',
      ),
      row: (context, todo) => TodoTile(
        todo: todo,
        today: widget.today(),
        onTap: () => _open(context, todo),
        leading: Checkbox(
          value: todo.done,
          semanticLabel: 'Mark as done',
          onChanged: (_) => _tick(context, todo),
        ),
      ),
    ),
    box: (_) => CaptureBar(
      todos: widget.todos,
      drafts: widget.drafts,
      today: widget.today,
    ),
  );
}
