import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/draft_capture.dart';
import '../domain/todo.dart';
import '../domain/todo_data_access.dart';
import 'capture_bar.dart';
import 'edit_todo_page.dart';
import 'message.dart';
import 'todo_tile.dart';

/// The open to-dos, with a box at the bottom to add more.
class InboxPage extends StatefulWidget {
  const InboxPage({
    super.key,
    required this.todos,
    required this.drafts,
    this.today = _today,
  });

  final TodoDataAccess todos;
  final DraftCaptureDataAccess drafts;

  /// The current date. Tests can pass their own.
  final Day Function() today;

  static Day _today() => Day.of(DateTime.now());

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  late final _inbox = widget.todos.watchInbox();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The date may have changed while the app was out of sight.
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _tick(BuildContext context, Todo todo) async {
    final messenger = ScaffoldMessenger.of(context);
    final ticked = await tryToSave(messenger, () => widget.todos.tick(todo.id));
    if (!ticked || !messenger.mounted) return;
    _offerUndo(messenger, 'Done', todo);
  }

  Future<void> _open(BuildContext context, Todo todo) async {
    final messenger = ScaffoldMessenger.of(context);
    // Otherwise the keyboard opens again on the way back.
    FocusManager.instance.primaryFocus?.unfocus();
    final outcome = await Navigator.push(
      context,
      MaterialPageRoute<EditOutcome>(
        builder: (_) =>
            EditTodoPage(todo: todo, todos: widget.todos, today: widget.today),
      ),
    );
    if (!messenger.mounted) return;
    switch (outcome) {
      case EditOutcome.archived:
        _offerUndo(messenger, 'Archived', todo);
      case EditOutcome.deleted:
        showNotice(messenger, 'Deleted: ${todo.title}');
      case null:
    }
  }

  void _offerUndo(ScaffoldMessengerState messenger, String what, Todo todo) =>
      showNotice(
        messenger,
        '$what: ${todo.title}',
        onUndo: () => tryToSave(messenger, () => widget.todos.putBack(todo.id)),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Inbox')),
    // Messages belong to the inner Scaffold, so they show above the capture bar
    // and not over it.
    body: ScaffoldMessenger(
      child: Column(
        children: [
          Expanded(
            // This context is below the outer Scaffold, which has already made
            // room for the keyboard.
            child: Builder(
              builder: (context) => MediaQuery.removePadding(
                context: context,
                removeBottom: true,
                child: Scaffold(body: _content()),
              ),
            ),
          ),
          CaptureBar(
            todos: widget.todos,
            drafts: widget.drafts,
            today: widget.today,
          ),
        ],
      ),
    ),
  );

  Widget _content() => StreamBuilder(
    stream: _inbox,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Message(
          title: 'Your to-dos could not be loaded',
          detail: '${snapshot.error}',
        );
      }
      return switch (snapshot.data) {
        null => const Center(child: CircularProgressIndicator()),
        [] => const Message(
          title: 'Your inbox is empty',
          detail: 'Open to-dos appear here.',
        ),
        final todos => _list(todos),
      };
    },
  );

  Widget _list(List<Todo> todos) {
    final today = widget.today();
    return ListView.builder(
      itemCount: todos.length,
      itemBuilder: (context, index) {
        final todo = todos[index];
        return TodoTile(
          key: ValueKey(todo.id),
          todo: todo,
          today: today,
          onTap: () => _open(context, todo),
          leading: Checkbox(
            value: todo.done,
            semanticLabel: 'Mark as done',
            onChanged: (_) => _tick(context, todo),
          ),
        );
      },
    );
  }
}
