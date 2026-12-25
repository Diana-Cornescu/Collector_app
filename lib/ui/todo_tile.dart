import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import '../domain/todo.dart';
import 'item_fields.dart';

/// One to-do in a list: title, due date and flags, with [leading] before them.
class TodoTile extends StatelessWidget {
  const TodoTile({
    super.key,
    required this.todo,
    required this.today,
    required this.leading,
    required this.onTap,
  });

  final Todo todo;
  final Day today;
  final Widget leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: leading,
    title: Text(todo.title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: switch (todo.dueDate) {
      null => null,
      final date => Text(
        describeDay(context, date, today: today),
        semanticsLabel:
            '${todo.isOverdue(today) ? 'Overdue' : 'Due'} '
            '${describeDay(context, date, today: today)}',
        style: todo.isOverdue(today)
            ? TextStyle(color: Theme.of(context).colorScheme.error)
            : null,
      ),
    },
    trailing: todo.priority == Priority.none ? null : Flags(todo.priority),
  );
}
