import 'package:collector/data/app_database.dart';
import 'package:collector/data/drift_todo_data_access.dart';
import 'package:collector/data/example_todos.dart';
import 'package:collector/domain/day.dart';
import 'package:collector/domain/draft_capture.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/todo.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftTodoDataAccess todos;
  // Late on the last day of a year, so relative dates cross into the next one.
  final now = DateTime(2026, 12, 31, 23, 30);
  final today = Day(2026, 12, 31);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    todos = DriftTodoDataAccess(db);
  });
  tearDown(() => db.close());

  Future<void> addExamples({bool development = true, bool seed = true}) =>
      addExampleTodos(db, development: development, seed: seed, now: now);
  Future<List<Todo>> inbox() => todos.watchInbox().first;
  Future<List<Todo>> archive() => todos.watchArchive().first;

  test('cover every case the screens have to show', () async {
    await addExamples();
    final open = await inbox();
    expect({for (final t in open) t.priority}, Priority.values.toSet());
    expect(open.where((t) => t.isOverdue(today)), isNotEmpty);
    expect(open.where((t) => t.dueDate == today), isNotEmpty);
    expect(
      open.where((t) => (t.dueDate?.compareTo(today) ?? 0) > 0),
      isNotEmpty,
    );
    expect(open.where((t) => t.dueDate == null), isNotEmpty);
    expect(open.where((t) => t.title.length > 200), isNotEmpty);
    expect({for (final t in await archive()) t.done}, {true, false});
  });

  test('were all created in the past, at different times', () async {
    await addExamples();
    final all = [...await inbox(), ...await archive()];
    final times = {for (final t in all) t.createdAt};
    expect(times, hasLength(all.length));
    for (final t in all) {
      expect(t.createdAt.isAfter(now), isFalse);
      expect(t.lastEditedAt.isBefore(t.createdAt), isFalse);
    }
  });

  test('are not added twice', () async {
    await addExamples();
    final before = await inbox();
    await addExamples();
    expect(await inbox(), before);
  });

  test('are not added when there is any to-do, even an archived one', () async {
    await todos.add(const DraftCapture(title: 'Mine'));
    await addExamples();
    expect((await inbox()).single.title, 'Mine');

    await todos.tick((await inbox()).single.id);
    await addExamples();
    expect(await inbox(), isEmpty);
    expect(await archive(), hasLength(1));
  });

  test('are not added when turned off or in the real version', () async {
    await addExamples(seed: false);
    await addExamples(development: false);
    expect(await inbox(), isEmpty);
    expect(await archive(), isEmpty);
  });
}
