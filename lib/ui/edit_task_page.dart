import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/pinnable_item.dart';
import '../domain/shortlist_data_access.dart';
import '../domain/task.dart';
import 'edit_item_page.dart';
import 'item_fields.dart';

/// The edit page for a task: title, flags and due date.
class EditTaskPage extends StatefulWidget {
  const EditTaskPage({
    super.key,
    required this.type,
    required this.task,
    required this.tasks,
    required this.shortlist,
    required this.today,
  });

  /// What the task is, such as "to-do".
  final String type;
  final Task task;
  final TaskDataAccess tasks;
  final ShortlistDataAccess shortlist;
  final Day Function() today;

  @override
  State<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends State<EditTaskPage> {
  late var _priority = widget.task.priority;
  late var _dueDate = widget.task.dueDate;

  @override
  Widget build(BuildContext context) => EditItemPage(
    type: widget.type,
    item: widget.task,
    items: widget.tasks,
    shortlist: widget.shortlist,
    today: widget.today,
    pins: switch (widget.tasks) {
      final PinnableDataAccess pins => pins,
      _ => null,
    },
    fieldsChanged:
        _priority != widget.task.priority || _dueDate != widget.task.dueDate,
    onSave: (title) => widget.tasks.edit(
      widget.task.id,
      title: title,
      priority: _priority,
      dueDate: _dueDate,
    ),
    fields: FlagAndDayFields(
      priority: _priority,
      onPriorityChanged: (priority) => setState(() => _priority = priority),
      dayLabel: 'Due date',
      day: _dueDate,
      onDayChanged: (day) => setState(() => _dueDate = day),
      today: widget.today,
    ),
  );
}
