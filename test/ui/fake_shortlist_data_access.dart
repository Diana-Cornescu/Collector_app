import 'dart:async';

import 'package:collector/domain/day.dart';
import 'package:collector/domain/item.dart';
import 'package:collector/domain/routine.dart';
import 'package:collector/domain/shortlist.dart';
import 'package:collector/domain/shortlist_data_access.dart';

import 'fake_item_data_access.dart';

typedef _Row = ({int? ownDays, DateTime addedAt, DateTime? resetAt});

/// Keeps the shortlist in memory, so screen tests need no database.
class FakeShortlistDataAccess implements ShortlistDataAccess {
  /// The items on it come from [sources], and the titles of their goals and
  /// projects from [parents], which has them by the id of the item.
  FakeShortlistDataAccess([this.sources = const [], this.parents = const {}]);

  final List<FakeItemDataAccess> sources;
  final Map<String, String> parents;

  /// The setting.
  int defaultDays = defaultDecayDays;

  /// The current time.
  DateTime now = DateTime(2026, 12, 25, 12);

  /// While true, every change fails and nothing is saved.
  bool failing = false;

  /// How often it was asked to clean up.
  int cleanUps = 0;

  final _rows = <(ShortlistType, String), _Row>{};
  final _changes = StreamController<void>.broadcast(sync: true);

  Item? _item(ShortlistType type, String id) => sources
      .map((source) => source[id])
      .whereType<Item>()
      .where((item) => ShortlistType.of(item) == type)
      .firstOrNull;

  List<ShortlistEntry> get entries => [
    for (final MapEntry(key: (type, id), value: row) in _rows.entries)
      if (_item(type, id) case final item?
          when !item.archived && !_doneSince(item, row.addedAt))
        ShortlistEntry(
          item: item,
          parentTitle: parents[id],
          ownDays: row.ownDays,
          defaultDays: defaultDays,
          addedAt: row.addedAt,
          resetAt: row.resetAt,
        ),
  ];

  bool _doneSince(Item item, DateTime time) =>
      item is Routine && (item.lastDone?.isAfter(time) ?? false);

  /// The entry of one item, or null if it is not on the shortlist.
  ShortlistEntry? operator [](String id) => shortlistOrder(
    entries,
    Day.of(now),
  ).where((entry) => entry.item.id == id).firstOrNull;

  /// Puts an item on the shortlist as it would be after a while.
  void put(
    ShortlistType type,
    String id, {
    int daysAgo = 0,
    int? ownDays,
    DateTime? resetAt,
  }) => _save(type, id, (
    ownDays: ownDays,
    addedAt: DateTime(now.year, now.month, now.day - daysAgo, 12).toUtc(),
    resetAt: resetAt,
  ));

  /// Emits the list again, as after a change to the setting.
  void emit() => _changes.add(null);

  @override
  Stream<List<ShortlistEntry>> watch() => Stream.multi((listener) {
    listener.add(entries);
    final subscriptions = [
      for (final changes in [
        _changes.stream,
        for (final source in sources) source.changes,
      ])
        changes.listen((_) => listener.add(entries)),
    ];
    listener.onCancel = () =>
        Future.wait([for (final each in subscriptions) each.cancel()]);
  });

  void _save(ShortlistType type, String id, _Row? row) {
    if (failing) throw StateError('storage unavailable');
    row == null ? _rows.remove((type, id)) : _rows[(type, id)] = row;
    emit();
  }

  @override
  Future<void> add(ShortlistType type, String id) async {
    if (_item(type, id)?.archived ?? true) throw StateError('nothing to add');
    if (this[id] != null) return;
    put(type, id);
  }

  @override
  Future<void> remove(ShortlistType type, String id) async =>
      _save(type, id, null);

  @override
  Future<void> resetDecay(ShortlistType type, String id) async {
    final row = _rows[(type, id)]!;
    if (row.resetAt != null) throw StateError('was reset before');
    _save(type, id, (
      ownDays: row.ownDays,
      addedAt: row.addedAt,
      resetAt: now.toUtc(),
    ));
  }

  @override
  Future<void> setOwnDays(ShortlistType type, String id, int? days) async {
    final row = _rows[(type, id)]!;
    _save(type, id, (
      ownDays: days,
      addedAt: row.addedAt,
      resetAt: row.resetAt,
    ));
  }

  @override
  Future<void> cleanUp() async {
    if (failing) throw StateError('storage unavailable');
    cleanUps++;
  }
}
