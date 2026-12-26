import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/todo_data_access.dart';
import 'capture_bar.dart';
import 'item_archive_page.dart';
import 'item_list.dart';
import 'list_page.dart';
import 'message.dart';
import 'task_tile.dart';

/// The open to-dos, with a box at the bottom to add more.
class InboxPage extends StatefulWidget {
  const InboxPage({super.key, required this.todos, this.today = currentDay});

  final TodoDataAccess todos;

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

  @override
  Widget build(BuildContext context) => ListPage(
    title: 'Inbox',
    actions: [ArchiveButton(page: _archivePage)],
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
