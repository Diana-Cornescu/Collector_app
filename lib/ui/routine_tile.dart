import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/routine.dart';
import '../domain/routine_data_access.dart';
import 'message.dart';

/// One routine in a list: a button to mark it as done, title, and how long ago
/// it was last done.
class RoutineTile extends StatelessWidget {
  const RoutineTile({
    super.key,
    required this.routine,
    required this.routines,
    required this.today,
  });

  final Routine routine;
  final RoutineDataAccess routines;
  final Day Function() today;

  Future<void> _markDone(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final Routine(:id, :title, :lastDone) = routine;
    final marked = await tryToSave(messenger, () => routines.markDone(id));
    if (!marked || !messenger.mounted) return;
    showUndo(
      messenger,
      'Done: $title',
      () => routines.restoreLastDone(id, lastDone),
    );
  }

  @override
  Widget build(BuildContext context) => ListTile(
    // Not a checkbox, because a routine never stays ticked.
    leading: IconButton(
      tooltip: 'Mark as done',
      icon: const Icon(Icons.check_circle_outline),
      onPressed: () => _markDone(context),
    ),
    title: Text(routine.title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: Text(switch (routine.daysSinceDone(today())) {
      null => 'Not done yet',
      0 => 'Last done today',
      1 => 'Last done yesterday',
      final days => 'Last done $days days ago',
    }),
  );
}
