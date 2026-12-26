import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/routine.dart';
import '../domain/routine_data_access.dart';
import '../domain/shortlist_data_access.dart';
import 'edit_item_page.dart';
import 'edit_routine_page.dart';
import 'item_fields.dart';
import 'message.dart';

/// One routine in a list: a button to mark it as done, title, how long ago it was
/// last done, and whether it is pinned. Tapping it opens its edit page.
///
/// With a [kind], it is a row on the shortlist, which has several types.
class RoutineTile extends StatelessWidget {
  const RoutineTile({
    super.key,
    required this.routine,
    required this.routines,
    required this.shortlist,
    required this.today,
    this.kind,
    this.end,
  });

  final Routine routine;
  final RoutineDataAccess routines;
  final ShortlistDataAccess shortlist;
  final Day Function() today;

  /// As in [KindLine].
  final String? kind;

  /// Shown at the end of the row, in place of the pin.
  final Widget? end;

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

  Future<void> _open(BuildContext context) => openEditPage(
    context,
    EditRoutinePage(
      routine: routine,
      routines: routines,
      shortlist: shortlist,
      today: today,
    ),
    undo: (result) =>
        routines.putBack(routine.id, undo: true, pinned: result.pinned),
  );

  String get _lastDone => switch (routine.daysSinceDone(today())) {
    null => 'Not done yet',
    0 => 'Last done today',
    1 => 'Last done yesterday',
    final days => 'Last done $days days ago',
  };

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: () => _open(context),
    // Not a checkbox, because a routine never stays ticked.
    leading: IconButton(
      tooltip: 'Mark as done',
      icon: const Icon(Icons.check_circle_outline),
      onPressed: () => _markDone(context),
    ),
    title: Text(routine.title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: switch (kind) {
      null => Text(_lastDone),
      final kind => KindLine(
        kind: kind,
        detail: Text(_lastDone[0].toLowerCase() + _lastDone.substring(1)),
      ),
    },
    trailing: rowEnd(null, pinned: routine.pinned && end == null, last: end),
  );
}
