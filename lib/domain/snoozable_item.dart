import 'item.dart';
import 'pinnable_item.dart';

/// An item that can be put on hold.
abstract class SnoozableItem extends Item implements PinnableItem {
  const SnoozableItem({
    required super.id,
    required super.title,
    required this.snooze,
    required this.pinned,
    required super.archived,
    required super.createdAt,
    required super.lastEditedAt,
  });

  /// On hold. An item is active when this is false.
  final bool snooze;

  @override
  final bool pinned;
}

/// [items] in the order they are shown: pinned ones first, then by title, with
/// the snoozed ones apart.
({List<T> active, List<T> snoozed}) snoozeOrder<T extends SnoozableItem>(
  Iterable<T> items,
) {
  final sorted = pinnedFirst(titleOrder(items));
  return (
    active: [
      for (final item in sorted)
        if (!item.snooze) item,
    ],
    snoozed: [
      for (final item in sorted)
        if (item.snooze) item,
    ],
  );
}

/// [items] in alphabetical order, whatever the capital letters.
List<T> titleOrder<T extends Item>(Iterable<T> items) =>
    [...items]..sort((a, b) {
      final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
      // Keeps the order steady when two have the same title.
      return byTitle != 0 ? byTitle : a.id.compareTo(b.id);
    });
