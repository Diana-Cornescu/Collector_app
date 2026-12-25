import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import 'pick_day.dart';
import 'todo_tile.dart';

/// Goes from no flags to one, to two, and back to none.
class FlagButton extends StatelessWidget {
  const FlagButton({
    super.key,
    required this.priority,
    required this.onChanged,
  });

  final Priority priority;
  final ValueChanged<Priority> onChanged;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: switch (priority) {
      Priority.none => 'No flags',
      Priority.oneFlag => 'One flag',
      Priority.twoFlags => 'Two flags',
    },
    icon: priority == Priority.none
        ? const Icon(Icons.outlined_flag)
        : Flags(priority),
    onPressed: () => onChanged(
      Priority.values[(priority.index + 1) % Priority.values.length],
    ),
  );
}

/// Opens the date picker.
class DueDateButton extends StatelessWidget {
  const DueDateButton({
    super.key,
    required this.dueDate,
    required this.today,
    required this.onChanged,
  });

  final Day? dueDate;
  final Day Function() today;
  final ValueChanged<Day?> onChanged;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Due date',
    icon: const Icon(Icons.event),
    onPressed: () async {
      final picked = await pickDay(context, selected: dueDate, today: today());
      if (picked != null && context.mounted) onChanged(picked);
    },
  );
}

/// The chosen due date, with a button to remove it.
class DueDateChip extends StatelessWidget {
  const DueDateChip({
    super.key,
    required this.dueDate,
    required this.today,
    required this.onRemoved,
  });

  final Day dueDate;
  final Day today;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) => InputChip(
    label: Text(describeDay(context, dueDate, today: today)),
    deleteButtonTooltipMessage: 'Remove due date',
    onDeleted: onRemoved,
  );
}
