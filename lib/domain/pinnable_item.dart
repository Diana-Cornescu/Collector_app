import 'item.dart';
import 'pin_limit.dart';

/// An item that can be pinned to the top of its page.
abstract interface class PinnableItem implements Item {
  bool get pinned;
}

/// The pinned [items], then the rest, each in the order given.
List<T> pinnedFirst<T extends PinnableItem>(Iterable<T> items) => [
  ...items.where((item) => item.pinned),
  ...items.where((item) => !item.pinned),
];

/// The changes that work the same for every type that can be pinned. Archiving
/// an item also unpins it.
abstract interface class PinnableDataAccess implements ItemDataAccess {
  /// Throws a [PinLimitReached] if there is no room for another pin of this
  /// type. Does nothing if the item is already pinned.
  Future<void> pin(String id);

  Future<void> unpin(String id);

  /// Takes an item out of the archive, unpinned. To undo archiving a [pinned]
  /// item, say so, and it is pinned again if there is still room.
  @override
  Future<void> putBack(String id, {bool undo = false, bool pinned = false});
}
