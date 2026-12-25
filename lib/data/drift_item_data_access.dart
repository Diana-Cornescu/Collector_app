import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/item.dart';
import 'app_database.dart';
import 'tables.dart';

/// Saves and loads one type of item. Each type adds its own fields and rules.
///
/// [T] is the item's table, [R] a row in it and [I] the item itself.
abstract class DriftItemDataAccess<T extends ItemTable, R, I extends Item>
    implements ItemDataAccess {
  /// Tests can pass their own clock and ids.
  DriftItemDataAccess(
    this.db,
    this.table, {
    this._now = DateTime.now,
    String Function()? newId,
  }) : _newId = newId ?? const Uuid().v4;

  final AppDatabase db;
  final TableInfo<T, R> table;
  final DateTime Function() _now;
  final String Function() _newId;

  I toItem(R row);

  /// Items that are not archived, in no particular order.
  Stream<List<I>> watchOpen() =>
      (db.select(table)..where((t) => t.archived.not())).map(toItem).watch();

  /// Archived items, latest change first.
  Stream<List<I>> watchArchive() =>
      (db.select(table)
            ..where((t) => t.archived)
            ..orderBy([
              (t) => OrderingTerm.desc(t.lastEditedAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .map(toItem)
          .watch();

  /// Adds the row that [row] makes from a new id and the current time.
  Future<void> insert(Insertable<R> Function(String id, DateTime time) row) =>
      db.into(table).insert(row(_newId(), _time()));

  /// Saves [fields] and updates the edit time.
  Future<void> change(String id, Insertable<R> fields) async {
    final changed = await (db.update(table)..where((t) => t.id.equals(id)))
        .write(
          RawValuesInsertable({
            ...fields.toColumns(false),
            'last_edited_at': Variable(_time()),
          }),
        );
    if (changed == 0) {
      throw StateError('There is nothing in ${table.actualTableName} with $id');
    }
  }

  @override
  Future<void> archive(String id) => _setArchived(id, true);

  @override
  Future<void> putBack(String id) => _setArchived(id, false);

  @override
  Future<void> delete(String id) =>
      (db.delete(table)..where((t) => t.id.equals(id))).go();

  Future<void> _setArchived(String id, bool archived) =>
      change(id, RawValuesInsertable({'archived': Variable(archived)}));

  /// [text] cleaned up. Throws an [ArgumentError] if it is blank.
  String checkedTitle(String text) {
    final title = cleanTitle(text);
    if (title.isEmpty) throw ArgumentError.value(text, 'title', 'is blank');
    return title;
  }

  /// The current time as it is saved: UTC, to the millisecond.
  DateTime _time() => DateTime.fromMillisecondsSinceEpoch(
    _now().millisecondsSinceEpoch,
    isUtc: true,
  );
}
