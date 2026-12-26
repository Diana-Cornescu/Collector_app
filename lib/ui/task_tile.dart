import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/pinnable_item.dart';
import '../domain/priority.dart';
import '../domain/shortlist_data_access.dart';
import '../domain/task.dart';
import 'edit_item_page.dart';
import 'edit_task_page.dart';
import 'item_fields.dart';
import 'message.dart';

/// One task in a list: a checkbox to tick it off or put it back, title, due date,
/// flags and whether it is pinned. One archived by hand has an icon in place of
/// the checkbox. Tapping it opens its edit page.
///
/// With a [kind], it is a row on the shortlist, which has several types.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.type,
    required this.task,
    required this.tasks,
    required this.shortlist,
    required this.today,
    this.kind,
    this.end,
  });

  /// What the task is, such as "to-do".
  final String type;
  final Task task;
  final TaskDataAccess tasks;
  final ShortlistDataAccess shortlist;
  final Day Function() today;

  /// As in [KindLine].
  final String? kind;

  /// Shown at the end of the row, in place of the pin.
  final Widget? end;

  bool get _pinned => switch (task) {
    PinnableItem(:final pinned) => pinned,
    _ => false,
  };

  Future<void> _tick(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ticked = await tryToSave(messenger, () => tasks.tick(task.id));
    if (!ticked || !messenger.mounted) return;
    showUndo(messenger, 'Done: ${task.title}', () => _undo(pinned: _pinned));
  }

  Future<void> _untick(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final worked = await tryToSave(messenger, () => tasks.putBack(task.id));
    if (worked && messenger.mounted) {
      showNotice(messenger, '${EditOutcome.putBack.label}: ${task.title}');
    }
  }

  /// Puts the task back as it was, together with its pin and its place on the
  /// shortlist.
  Future<void> _undo({required bool pinned}) => switch (tasks) {
    final PinnableDataAccess pins => pins.putBack(
      task.id,
      undo: true,
      pinned: pinned,
    ),
    _ => tasks.putBack(task.id, undo: true),
  };

  Future<void> _open(BuildContext context) => openEditPage(
    context,
    EditTaskPage(
      type: type,
      task: task,
      tasks: tasks,
      shortlist: shortlist,
      today: today,
    ),
    undo: (result) => _undo(pinned: result.pinned),
  );

  Widget? _dueDate(BuildContext context) {
    final date = task.dueDate;
    if (date == null) return null;
    final today = this.today();
    final overdue = task.isOverdue(today);
    final day = describeDay(
      context,
      date,
      today: today,
      inSentence: kind != null,
    );
    return Text(
      kind == null ? day : 'due $day',
      semanticsLabel: '${overdue ? 'Overdue' : 'Due'} $day',
      style: overdue
          ? TextStyle(color: Theme.of(context).colorScheme.error)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dueDate = _dueDate(context);
    return ListTile(
      onTap: () => _open(context),
      leading: task.archived && !task.done
          ? const SizedBox.square(
              dimension: kMinInteractiveDimension,
              child: Icon(Icons.archive_outlined),
            )
          : Checkbox(
              value: task.done,
              semanticLabel: task.done ? 'Put back' : 'Mark as done',
              onChanged: (_) => task.done ? _untick(context) : _tick(context),
            ),
      title: Text(task.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: switch (kind) {
        null => dueDate,
        final kind => KindLine(kind: kind, detail: dueDate),
      },
      trailing: rowEnd(
        task.priority == Priority.none ? null : Flags(task.priority),
        pinned: _pinned && end == null,
        last: end,
      ),
    );
  }
}
