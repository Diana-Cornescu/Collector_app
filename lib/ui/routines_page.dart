import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/routine_data_access.dart';
import '../domain/settings_data_access.dart';
import '../domain/shortlist_data_access.dart';
import 'add_box.dart';
import 'item_archive_page.dart';
import 'item_list.dart';
import 'list_page.dart';
import 'message.dart';
import 'routine_tile.dart';
import 'settings_page.dart';

/// The routines, stalest first, with a box at the bottom to add more.
class RoutinesPage extends StatefulWidget {
  const RoutinesPage({
    super.key,
    required this.routines,
    required this.shortlist,
    required this.settings,
    this.today = currentDay,
  });

  final RoutineDataAccess routines;
  final ShortlistDataAccess shortlist;
  final SettingsDataAccess settings;

  /// The current date. Tests can pass their own.
  final Day Function() today;

  @override
  State<RoutinesPage> createState() => _RoutinesPageState();
}

class _RoutinesPageState extends State<RoutinesPage> {
  late final _routines = widget.routines.watchOpen();

  Widget _archivePage() => ItemArchivePage(
    type: 'routine',
    place: 'routines',
    archive: widget.routines.watchArchive(),
    items: widget.routines,
    today: widget.today,
    emptyDetail: 'Routines you archive appear here.',
  );

  @override
  Widget build(BuildContext context) => ListPage(
    title: 'Routines',
    actions: [
      ArchiveButton(page: _archivePage),
      SettingsButton(settings: widget.settings),
    ],
    list: (_) => ItemList(
      items: _routines,
      failed: 'Your routines could not be loaded',
      empty: const Message(
        title: 'You have no routines yet',
        detail: 'Add one below.',
      ),
      row: (_, routine) => RoutineTile(
        routine: routine,
        routines: widget.routines,
        shortlist: widget.shortlist,
        today: widget.today,
      ),
    ),
    box: (_) => AddBox(hint: 'Add a routine', onAdd: widget.routines.add),
  );
}
