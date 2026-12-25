import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/todo.dart';
import '../domain/todo_data_access.dart';
import 'message.dart';
import 'todo_tile.dart';

/// The open to-dos.
class InboxPage extends StatefulWidget {
  const InboxPage({super.key, required this.todos, this.today = _today});

  final TodoDataAccess todos;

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

  Future<void> _tick(Todo todo) async {
    final messenger = ScaffoldMessenger.of(context);
    final ticked = await tryToSave(messenger, () => widget.todos.tick(todo.id));
    if (!ticked || !messenger.mounted) return;
    showNotice(
      messenger,
      'Done: ${todo.title}',
      onUndo: () => tryToSave(messenger, () => widget.todos.putBack(todo.id)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Inbox')),
    body: StreamBuilder(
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
    ),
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
          leading: Checkbox(
            value: todo.done,
            semanticLabel: 'Mark as done',
            onChanged: (_) => _tick(todo),
          ),
        );
      },
    );
  }
}
