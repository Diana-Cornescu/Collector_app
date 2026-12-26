import 'dart:async';

import 'package:collector/domain/item.dart';

/// Keeps items in memory, so screen tests need no database.
abstract class FakeItemDataAccess<T extends Item> implements ItemDataAccess {
  FakeItemDataAccess(List<T> items)
    : _items = {for (final item in items) item.id: item};

  final Map<String, T> _items;
  final _changes = StreamController<void>.broadcast(sync: true);
  var _edits = 0;

  /// While true, every change fails and nothing is saved.
  bool failing = false;

  /// The items that were put back, and whether each was an undo.
  final putBacks = <({String id, bool undo})>[];

  /// When set, adding waits for this, to act out slow storage.
  Completer<void>? addWaitsFor;

  /// Emits after every change.
  Stream<void> get changes => _changes.stream;

  Iterable<T> get all => _items.values;

  T? operator [](String id) => _items[id];

  /// Emits what [read] returns, now and after every change.
  Stream<R> watch<R>(R Function() read) => Stream.multi((listener) {
    listener.add(read());
    final changes = _changes.stream.listen((_) => listener.add(read()));
    listener.onCancel = changes.cancel;
  });

  Stream<List<T>> watchArchive() => watch(
    () =>
        all.where((item) => item.archived).toList()
          ..sort((a, b) => b.lastEditedAt.compareTo(a.lastEditedAt)),
  );

  Future<void> addNew(T Function(String id, DateTime time) item) async {
    await addWaitsFor?.future;
    save(item('new-${_items.length}', time()));
  }

  @override
  Future<void> delete(String id) async {
    _failIfAsked();
    _items.remove(id);
    _changes.add(null);
  }

  void save(T item) {
    _failIfAsked();
    _items[item.id] = item;
    _changes.add(null);
  }

  void _failIfAsked() {
    if (failing) throw StateError('storage unavailable');
  }

  /// Later than every time used in the tests, and later each time.
  DateTime time() => DateTime.utc(2030).add(Duration(seconds: _edits++));
}
