import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/todo.dart';
import '../domain/todo_data_access.dart';
import 'edit_item_page.dart';
import 'item_fields.dart';

/// The edit page for a to-do: title, flags and due date.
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
  late var _priority = widget.todo.priority;
  late var _dueDate = widget.todo.dueDate;

  @override
  Widget build(BuildContext context) => EditItemPage(
    type: 'to-do',
    item: widget.todo,
    items: widget.todos,
    fieldsChanged:
        _priority != widget.todo.priority || _dueDate != widget.todo.dueDate,
    onSave: (title) => widget.todos.edit(
      widget.todo.id,
      title: title,
      priority: _priority,
      dueDate: _dueDate,
    ),
    fields: Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FlagButton(
          priority: _priority,
          onChanged: (priority) => setState(() => _priority = priority),
        ),
        DayButton(
          label: 'Due date',
          day: _dueDate,
          today: widget.today,
          onChanged: (dueDate) => setState(() => _dueDate = dueDate),
        ),
        if (_dueDate case final dueDate?)
          DayChip(
            label: 'Due date',
            day: dueDate,
            today: widget.today(),
            onRemoved: () => setState(() => _dueDate = null),
          ),
      ],
    ),
  );
}
