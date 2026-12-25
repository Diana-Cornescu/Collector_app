import 'package:collector/data/app_database.dart';
import 'package:collector/data/drift_draft_capture_data_access.dart';
import 'package:collector/domain/day.dart';
import 'package:collector/domain/draft_capture.dart';
import 'package:collector/domain/priority.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftDraftCaptureDataAccess drafts;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    drafts = DriftDraftCaptureDataAccess(db);
  });
  tearDown(() => db.close());

  test('is empty at first', () async {
    expect(await drafts.read(), const DraftCapture());
  });

  test('keeps the text exactly as typed, with flags and date', () async {
    final draft = DraftCapture(
      title: ' Buy\nmi ',
      priority: Priority.twoFlags,
      dueDate: Day(2026, 12, 28),
    );
    await drafts.save(draft);
    expect(await drafts.read(), draft);
  });

  test('keeps only the latest, including what was removed', () async {
    await drafts.save(
      DraftCapture(
        title: 'Buy milk',
        priority: Priority.oneFlag,
        dueDate: Day(2026, 12, 28),
      ),
    );
    await drafts.save(const DraftCapture(title: 'Buy'));
    expect(await drafts.read(), const DraftCapture(title: 'Buy'));
  });

  test('can be cleared, even when already empty', () async {
    await drafts.save(const DraftCapture(title: 'Buy'));
    await drafts.clear();
    await drafts.clear();
    expect(await drafts.read(), const DraftCapture());
  });

  test('keeps the last of several quick saves', () async {
    await Future.wait([
      for (final text in ['B', 'Bu', 'Buy'])
        drafts.save(DraftCapture(title: text)),
    ]);
    expect((await drafts.read()).title, 'Buy');
  });
}
