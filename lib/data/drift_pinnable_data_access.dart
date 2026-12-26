import 'package:drift/drift.dart';

import '../domain/pin_limit.dart';
import '../domain/pinnable_item.dart';
import 'drift_item_data_access.dart';
import 'number_settings.dart';
import 'pin_queries.dart';
import 'tables.dart';

/// Adds pinning to the data access of one type of item.
mixin DriftPinnableDataAccess<T extends PinTable, R, I extends PinnableItem>
    on DriftItemDataAccess<T, R, I>
    implements PinnableDataAccess {
  @override
  Future<void> pin(String id) => db.transaction(() async {
    final columns = table.asDslTable;
    final row =
        await (db.selectOnly(table)
              ..addColumns([columns.pinned])
              ..where(columns.id.equals(id) & columns.archived.not()))
            .getSingleOrNull();
    if (row == null) throw StateError('There is nothing to pin with $id');
    if (row.read(columns.pinned)!) return;
    final limit = await db.readNumber(NumberSetting.maxPins);
    if (await db.countPins(table) >= limit) throw PinLimitReached(limit);
    await _setPinned(id, true);
  });

  @override
  Future<void> unpin(String id) => _setPinned(id, false);

  Future<void> _setPinned(String id, bool pinned) =>
      change(id, RawValuesInsertable({'pinned': Variable(pinned)}));

  @override
  Future<void> putBack(String id, {bool undo = false, bool pinned = false}) =>
      db.transaction(() async {
        await super.putBack(id, undo: undo);
        if (!pinned) return;
        try {
          await pin(id);
        } on PinLimitReached {
          // Its place was taken, so it stays unpinned.
        }
      });

  /// Also unpins an item that is archived or put back, however that is done.
  @override
  Future<void> change(String id, Insertable<R> fields) {
    final columns = fields.toColumns(false);
    return super.change(
      id,
      RawValuesInsertable({
        ...columns,
        if (columns.containsKey('archived')) 'pinned': const Constant(false),
      }),
    );
  }
}
