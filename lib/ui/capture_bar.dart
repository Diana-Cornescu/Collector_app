import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import 'add_box.dart';
import 'item_fields.dart';

/// The box for adding tasks, with flags and a due date.
class CaptureBar extends StatefulWidget {
  const CaptureBar({
    super.key,
    required this.hint,
    required this.onAdd,
    required this.today,
  });

  final String hint;

  /// Saves a task, as in [AddBox].
  final Future<void> Function(
    String title, {
    required Priority priority,
    required Day? dueDate,
  })
  onAdd;
  final Day Function() today;

  @override
  State<CaptureBar> createState() => _CaptureBarState();
}

class _CaptureBarState extends State<CaptureBar> {
  var _priority = Priority.none;
  Day? _dueDate;

  Future<void> _add(String title) async {
    final priority = _priority;
    final dueDate = _dueDate;
    await widget.onAdd(title, priority: priority, dueDate: dueDate);
    if (!mounted) return;
    setState(() {
      // Keeps anything chosen while it was being saved.
      if (_priority == priority) _priority = Priority.none;
      if (_dueDate == dueDate) _dueDate = null;
    });
  }

  @override
  Widget build(BuildContext context) => AddBox(
    hint: widget.hint,
    onAdd: _add,
    above: switch (_dueDate) {
      null => null,
      final dueDate => DayChip(
        label: 'Due date',
        day: dueDate,
        today: widget.today(),
        onRemoved: () => setState(() => _dueDate = null),
      ),
    },
    buttons: [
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
    ],
  );
}
