import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import '../domain/todo.dart';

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

/// One or two flags side by side.
class Flags extends StatelessWidget {
  const Flags(this.priority, {super.key});

  final Priority priority;

  @override
  Widget build(BuildContext context) => Semantics(
    label: priority == Priority.oneFlag ? 'One flag' : 'Two flags',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < priority.flags; i++) const Icon(Icons.flag),
      ],
    ),
  );
}

/// [day] in a short form: "Today", "Tomorrow", "Mon, Dec 28", or "Jan 3, 2027"
/// in another year.
String describeDay(BuildContext context, Day day, {required Day today}) {
  if (day == today) return 'Today';
  if (day == Day.of(DateTime.utc(today.year, today.month, today.day + 1))) {
    return 'Tomorrow';
  }
  final date = DateTime(day.year, day.month, day.day);
  final format = MaterialLocalizations.of(context);
  return day.year == today.year
      ? format.formatMediumDate(date)
      : format.formatShortDate(date);
}
