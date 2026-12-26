import 'package:drift/drift.dart';

import 'app_database.dart';
import 'tables.dart';

/// What both pinning and changing the limit need to know.
extension PinQueries on AppDatabase {
  /// How many items in [table] are pinned, leaving out archived ones.
  Future<int> countPins(TableInfo<PinTable, Object?> table) async {
    final columns = table.asDslTable;
    final count = countAll(filter: columns.pinned & columns.archived.not());
    final row = await (selectOnly(table)..addColumns([count])).getSingle();
    return row.read(count)!;
  }
}
