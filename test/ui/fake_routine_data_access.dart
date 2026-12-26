import 'package:collector/domain/day.dart';
import 'package:collector/domain/item.dart';
import 'package:collector/domain/routine.dart';
import 'package:collector/domain/routine_data_access.dart';

import 'fake_item_data_access.dart';
import 'fake_pinnable_data_access.dart';

class FakeRoutineDataAccess extends FakeItemDataAccess<Routine>
    with FakePinnableDataAccess<Routine>
    implements RoutineDataAccess {
  FakeRoutineDataAccess([super.routines = const []]);

  @override
  Stream<List<Routine>> watchOpen() =>
      watch(() => routineOrder(all.where((r) => !r.archived)));

  @override
  Future<void> add(String title) => addNew(
    (id, time) => Routine(
      id: id,
      title: cleanTitle(title),
      lastDone: null,
      pinned: false,
      archived: false,
      createdAt: time,
      lastEditedAt: time,
    ),
  );

  @override
  Future<void> edit(
    String id, {
    required String title,
    required Day? lastDone,
  }) async => _change(
    id,
    title: cleanTitle(title),
    lastDone: () =>
        lastDoneOn(lastDone, before: this[id]!.lastDone, now: time()),
  );

  @override
  Future<void> markDone(String id) => restoreLastDone(id, time());

  @override
  Future<void> restoreLastDone(String id, DateTime? lastDone) =>
      _change(id, lastDone: () => lastDone);

  @override
  Future<void> archive(String id) => _change(id, archived: true);

  @override
  Future<void> takeOut(String id) => _change(id, archived: false);

  @override
  Future<void> setPinned(String id, bool pinned) => _change(id, pinned: pinned);

  Future<void> _change(
    String id, {
    String? title,
    DateTime? Function()? lastDone,
    bool? pinned,
    bool? archived,
  }) async {
    final routine = this[id]!;
    save(
      Routine(
        id: id,
        title: title ?? routine.title,
        lastDone: lastDone == null ? routine.lastDone : lastDone(),
        pinned: pinned ?? (archived == null && routine.pinned),
        archived: archived ?? routine.archived,
        createdAt: routine.createdAt,
        lastEditedAt: time(),
      ),
    );
  }
}
