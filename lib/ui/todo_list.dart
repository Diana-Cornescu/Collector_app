import 'package:material_ui/material_ui.dart';

import '../domain/todo.dart';
import 'message.dart';

/// A live list of to-dos, with progress, error and empty states.
class TodoList extends StatelessWidget {
  const TodoList({
    super.key,
    required this.todos,
    required this.failed,
    required this.empty,
    required this.row,
  });

  final Stream<List<Todo>> todos;

  /// The title shown when the list cannot be loaded.
  final String failed;

  /// Shown when there are no to-dos.
  final Message empty;
  final Widget Function(BuildContext context, Todo todo) row;

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: todos,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Message(title: failed, detail: '${snapshot.error}');
      }
      return switch (snapshot.data) {
        null => const Center(child: CircularProgressIndicator()),
        [] => empty,
        final todos => ListView.builder(
          itemCount: todos.length,
          itemBuilder: (context, index) => KeyedSubtree(
            key: ValueKey(todos[index].id),
            child: row(context, todos[index]),
          ),
        ),
      };
    },
  );
}
