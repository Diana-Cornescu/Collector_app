import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/todo.dart';
import '../domain/todo_data_access.dart';
import 'confirm.dart';
import 'message.dart';
import 'todo_list.dart';
import 'todo_tile.dart';

/// Ticked and hand-archived to-dos, latest first.
class ArchivePage extends StatefulWidget {
  const ArchivePage({super.key, required this.todos, required this.today});

  final TodoDataAccess todos;
  final Day Function() today;

  @override
  State<ArchivePage> createState() => _ArchivePageState();
}

class _ArchivePageState extends State<ArchivePage> {
  late final _archive = widget.todos.watchArchive();

  Future<void> _putBack(BuildContext context, Todo todo) async {
    final messenger = ScaffoldMessenger.of(context);
    final worked = await tryToSave(
      messenger,
      () => widget.todos.putBack(todo.id),
    );
    if (worked && messenger.mounted) {
      showNotice(messenger, 'Back in your inbox: ${todo.title}');
    }
  }

  Future<void> _delete(BuildContext context, Todo todo) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await confirmDeleteTodo(context, todo.title)) return;
    final worked = await tryToSave(
      messenger,
      () => widget.todos.delete(todo.id),
    );
    if (worked && messenger.mounted) {
      showNotice(messenger, 'Deleted: ${todo.title}');
    }
  }

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
    // Its own messenger, so a message here does not follow you to the inbox.
    child: Scaffold(
      appBar: AppBar(title: const Text('Archive')),
      body: TodoList(
        todos: _archive,
        failed: 'Your archive could not be loaded',
        empty: const Message(
          title: 'Your archive is empty',
          detail: 'To-dos you tick off or archive appear here.',
        ),
        row: _row,
      ),
    ),
  );

  Widget _row(BuildContext context, Todo todo) {
    final when = describeDay(
      context,
      Day.of(todo.lastEditedAt.toLocal()),
      today: widget.today(),
    );
    return ListTile(
      leading: Icon(todo.done ? Icons.check_circle : Icons.archive_outlined),
      title: Text(todo.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text('${todo.done ? 'Done' : 'Archived'} · $when'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Put back in the inbox',
            icon: const Icon(Icons.unarchive_outlined),
            onPressed: () => _putBack(context, todo),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outlined),
            onPressed: () => _delete(context, todo),
          ),
        ],
      ),
    );
  }
}
