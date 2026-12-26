import 'package:collector/domain/pin_limit.dart';
import 'package:collector/domain/pinnable_item.dart';

import 'fake_item_data_access.dart';

/// Adds pinning to the items kept in memory.
mixin FakePinnableDataAccess<T extends PinnableItem> on FakeItemDataAccess<T>
    implements PinnableDataAccess {
  int maxPins = defaultMaxPins;

  /// Saves the item with these changes and a new edit time.
  Future<void> setPinned(String id, bool pinned);

  /// Puts the item back, unpinned.
  Future<void> takeOut(String id);

  @override
  Future<void> pin(String id) async {
    if (this[id]!.pinned) return;
    final pins = all.where((item) => item.pinned && !item.archived);
    if (pins.length >= maxPins) throw PinLimitReached(maxPins);
    await setPinned(id, true);
  }

  @override
  Future<void> unpin(String id) => setPinned(id, false);

  @override
  Future<void> putBack(
    String id, {
    bool undo = false,
    bool pinned = false,
  }) async {
    putBacks.add((id: id, undo: undo));
    await takeOut(id);
    if (!pinned) return;
    try {
      await pin(id);
    } on PinLimitReached {
      // Its place was taken, so it stays unpinned.
    }
  }
}
