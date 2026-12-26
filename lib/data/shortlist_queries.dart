import 'package:drift/drift.dart';

import '../domain/shortlist.dart';
import 'app_database.dart';
import 'tables.dart';

/// What both the shortlist and the items on it need.
extension ShortlistQueries on AppDatabase {
  /// The table of the items of one [type].
  TableInfo<ItemTable, Object?> shortlistTable(ShortlistType type) =>
      switch (type) {
        ShortlistType.todo => todos,
        ShortlistType.strategy => strategies,
        ShortlistType.subtask => subtasks,
        ShortlistType.routine => routines,
      };

  Expression<bool> isShortlisted(ShortlistType type, Expression<String> id) =>
      shortlist.itemType.equalsValue(type) & shortlist.itemId.equalsExp(id);

  Future<void> removeFromShortlist(ShortlistType type, String id) =>
      (delete(shortlist)..where((_) => isShortlisted(type, Variable(id)))).go();

  /// Removes every row whose item is gone.
  Future<void> removeMissingFromShortlist() async {
    for (final type in ShortlistType.values) {
      final table = shortlistTable(type);
      final ids = selectOnly(table)..addColumns([table.asDslTable.id]);
      await (delete(shortlist)..where(
            (s) => s.itemType.equalsValue(type) & s.itemId.isNotInQuery(ids),
          ))
          .go();
    }
  }
}
