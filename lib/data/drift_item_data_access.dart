import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/item.dart';
import '../domain/shortlist.dart';
import 'app_database.dart';
import 'shortlist_queries.dart';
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

  /// What this is on the shortlist, or null for types that cannot be on it.
  ShortlistType? get shortlistType => null;

  /// Values to load with each row, besides its own columns.
  List<Expression> get extraColumns => const [];

  /// The item in [result], which holds its row and the [extraColumns].
  I toItem(TypedResult result);

  /// [value] worked out from the rows of [other] that match [where].
  Expression<V> related<V extends Object>(
    TableInfo other,
    Expression<V> value,
    Expression<bool> where,
  ) => subqueryExpression(
    db.selectOnly(other)
      ..addColumns([value])
      ..where(where),
  );

  /// Items that match [where], latest change first.
  Stream<List<I>> watch(Expression<bool> Function(T) where) {
    final columns = table.asDslTable;
    return (db.select(table).addColumns(extraColumns)
          ..where(where(columns))
          ..orderBy([
            OrderingTerm.desc(columns.lastEditedAt),
            OrderingTerm.asc(columns.id),
          ]))
        .map(toItem)
        .watch();
  }

  Stream<List<I>> watchOpen() => watch((t) => t.archived.not());

  Stream<List<I>> watchArchive() => watch((t) => t.archived);

  /// The items of one parent, found by [where]: the open ones sorted by [order],
  /// and the archived ones with the latest change first.
  Stream<({List<I> open, List<I> archived})> watchChildren(
    Expression<bool> Function(T) where,
    List<I> Function(Iterable<I>) order,
  ) => watch(where).map(
    (all) => (
      open: order(all.where((item) => !item.archived)),
      archived: [
        for (final item in all)
          if (item.archived) item,
      ],
    ),
  );

  /// One item, or null once it no longer exists.
  Stream<I?> watchOne(String id) =>
      watch((t) => t.id.equals(id)).map((items) => items.firstOrNull);

  /// Adds the row that [row] makes from a new id and the current time.
  Future<void> insert(Insertable<R> Function(String id, DateTime time) row) =>
      db.into(table).insert(row(_newId(), currentTime()));

  /// Saves [fields] and updates the edit time.
  Future<void> change(String id, Insertable<R> fields) async {
    final changed = await (db.update(table)..where((t) => t.id.equals(id)))
        .write(
          RawValuesInsertable({
            ...fields.toColumns(false),
            'last_edited_at': Variable(currentTime()),
          }),
        );
    if (changed == 0) {
      throw StateError('There is nothing in ${table.actualTableName} with $id');
    }
  }

  @override
  Future<void> archive(String id) =>
      change(id, const RawValuesInsertable({'archived': Constant(true)}));

  @override
  Future<void> putBack(String id, {bool undo = false}) => takeOut(
    id,
    const RawValuesInsertable({'archived': Constant(false)}),
    undo: undo,
  );

  /// Saves [fields], which take the item out of the archive. Unless this is an
  /// [undo], it also loses its place on the shortlist.
  Future<void> takeOut(String id, Insertable<R> fields, {required bool undo}) =>
      db.transaction(() async {
        await change(id, fields);
        if (shortlistType case final type? when !undo) {
          await db.removeFromShortlist(type, id);
        }
      });

  @override
  Future<void> delete(String id) => db.transaction(() async {
    await (db.delete(table)..where((t) => t.id.equals(id))).go();
    // Also for the items that were deleted with it.
    await db.removeMissingFromShortlist();
  });

  /// [text] cleaned up. Throws an [ArgumentError] if it is blank.
  String checkedTitle(String text) {
    final title = cleanTitle(text);
    if (title.isEmpty) throw ArgumentError.value(text, 'title', 'is blank');
    return title;
  }

  /// The current time as it is saved: UTC, to the millisecond.
  DateTime currentTime() => DateTime.fromMillisecondsSinceEpoch(
    _now().millisecondsSinceEpoch,
    isUtc: true,
  );
}
