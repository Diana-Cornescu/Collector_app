import 'package:drift/drift.dart';

import '../domain/draft_capture.dart';
import 'app_database.dart';

class DriftDraftCaptureDataAccess implements DraftCaptureDataAccess {
  DriftDraftCaptureDataAccess(this._db);

  final AppDatabase _db;

  @override
  Future<DraftCapture> read() async {
    final row = await _db.select(_db.draftCaptures).getSingleOrNull();
    if (row == null) return const DraftCapture();
    return DraftCapture(
      title: row.title,
      priority: row.priority,
      dueDate: row.dueDate,
    );
  }

  @override
  Future<void> save(DraftCapture draft) => _db
      .into(_db.draftCaptures)
      .insertOnConflictUpdate(
        DraftCapturesCompanion.insert(
          id: const Value(1),
          title: Value(draft.title),
          priority: Value(draft.priority),
          dueDate: Value(draft.dueDate),
        ),
      );

  @override
  Future<void> clear() => _db.delete(_db.draftCaptures).go();
}
