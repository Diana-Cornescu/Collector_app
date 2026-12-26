import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/routine.dart';
import '../domain/routine_data_access.dart';
import '../domain/shortlist_data_access.dart';
import 'edit_item_page.dart';
import 'item_fields.dart';

/// The edit page for a routine: title and the day it was last done.
class EditRoutinePage extends StatefulWidget {
  const EditRoutinePage({
    super.key,
    required this.routine,
    required this.routines,
    required this.shortlist,
    required this.today,
  });

  final Routine routine;
  final RoutineDataAccess routines;
  final ShortlistDataAccess shortlist;
  final Day Function() today;

  @override
  State<EditRoutinePage> createState() => _EditRoutinePageState();
}

class _EditRoutinePageState extends State<EditRoutinePage> {
  late final _before = switch (widget.routine.lastDone) {
    null => null,
    final time => Day.of(time.toLocal()),
  };
  late var _lastDone = _before;

  @override
  Widget build(BuildContext context) => EditItemPage(
    type: 'routine',
    item: widget.routine,
    items: widget.routines,
    shortlist: widget.shortlist,
    today: widget.today,
    pins: widget.routines,
    fieldsChanged: _lastDone != _before,
    onSave: (title) => widget.routines.edit(
      widget.routine.id,
      title: title,
      lastDone: _lastDone,
    ),
    fields: Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Titled(
        title: 'Last done',
        child: DayField(
          label: 'Last done',
          day: _lastDone,
          today: widget.today,
          allowFuture: false,
          onChanged: (day) => setState(() => _lastDone = day),
        ),
      ),
    ),
  );
}
