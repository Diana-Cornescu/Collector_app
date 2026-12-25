import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/item.dart';
import 'confirm.dart';
import 'item_fields.dart';
import 'item_list.dart';
import 'message.dart';
import 'open_page.dart';

/// Opens an archive page.
class ArchiveButton extends StatelessWidget {
  const ArchiveButton({super.key, required this.page});

  final Widget Function() page;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Open archive',
    icon: const Icon(Icons.inventory_2_outlined),
    onPressed: () => openPage<void>(context, page()),
  );
}

/// The archived items of one type, latest first. Each can be put back or
/// deleted.
class ItemArchivePage<T extends Item> extends StatelessWidget {
  const ItemArchivePage({
    super.key,
    required this.type,
    required this.place,
    required this.archive,
    required this.items,
    required this.today,
    required this.emptyDetail,
    this.isDone,
    this.deleteWarning,
  });

  /// What the items are, such as "to-do".
  final String type;

  /// Where they are put back, such as "inbox".
  final String place;

  /// The archived items. Must stay the same stream when this is rebuilt.
  final Stream<List<T>> archive;
  final ItemDataAccess items;
  final Day Function() today;

  /// Says how items get here, for when there are none.
  final String emptyDetail;

  /// Whether an item is here because it was done, for types that can be.
  final bool Function(T item)? isDone;

  /// Says what else is deleted with an item, for types where that can happen.
  final String? Function(T item)? deleteWarning;

  Future<void> _putBack(BuildContext context, T item) async {
    final messenger = ScaffoldMessenger.of(context);
    final worked = await tryToSave(messenger, () => items.putBack(item.id));
    if (worked && messenger.mounted) {
      showNotice(messenger, 'Back in your $place: ${item.title}');
    }
  }

  Future<void> _delete(BuildContext context, T item) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirmDelete(
      context,
      type: type,
      title: item.title,
      warning: deleteWarning?.call(item),
    );
    if (!confirmed) return;
    final worked = await tryToSave(messenger, () => items.delete(item.id));
    if (worked && messenger.mounted) {
      showNotice(messenger, 'Deleted: ${item.title}');
    }
  }

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
    // Its own messenger, so a message here does not follow you back.
    child: Scaffold(
      appBar: AppBar(title: const Text('Archive')),
      body: ItemList(
        items: archive,
        failed: 'Your archive could not be loaded',
        empty: Message(title: 'Your archive is empty', detail: emptyDetail),
        row: _row,
      ),
    ),
  );

  Widget _row(BuildContext context, T item) {
    final done = isDone?.call(item) ?? false;
    final when = describeDay(
      context,
      Day.of(item.lastEditedAt.toLocal()),
      today: today(),
    );
    return ListTile(
      leading: Icon(done ? Icons.check_circle : Icons.archive_outlined),
      title: Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text('${done ? 'Done' : 'Archived'} · $when'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Put back in the $place',
            icon: const Icon(Icons.unarchive_outlined),
            onPressed: () => _putBack(context, item),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outlined),
            onPressed: () => _delete(context, item),
          ),
        ],
      ),
    );
  }
}
