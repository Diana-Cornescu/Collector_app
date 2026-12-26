import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/todo.dart';
import 'package:flutter_test/flutter_test.dart';

Todo todo({
  String id = 'a',
  String title = 'Take out the package',
  bool done = false,
  Day? dueDate,
  Priority priority = Priority.none,
  bool pinned = false,
  bool archived = false,
  DateTime? createdAt,
}) {
  final created = createdAt ?? DateTime.utc(2026, 12, 25, 10, 30, 0, 123);
  return Todo(
    id: id,
    title: title,
    done: done,
    dueDate: dueDate,
    priority: priority,
    pinned: pinned,
    archived: archived,
    createdAt: created,
    lastEditedAt: created,
  );
}

void main() {
  test('to-dos are equal only when every field is', () {
    expect(todo(), todo());
    expect(todo().hashCode, todo().hashCode);
    for (final other in [
      todo(id: 'b'),
      todo(title: 'Other'),
      todo(done: true),
      todo(dueDate: Day(2026, 1, 1)),
      todo(priority: Priority.oneFlag),
      todo(pinned: true),
      todo(archived: true),
      todo(createdAt: DateTime.utc(2020)),
    ]) {
      expect(other, isNot(todo()));
    }
  });

  test('pinned to-dos come first, both parts in inbox order', () {
    DateTime at(int hour) => DateTime.utc(2026, 12, 25, hour);
    final sorted = inboxOrder([
      todo(id: 'two flags', priority: Priority.twoFlags, createdAt: at(1)),
      todo(id: 'pinned old', pinned: true, createdAt: at(2)),
      todo(id: 'new', createdAt: at(9)),
      todo(id: 'pinned new', pinned: true, createdAt: at(3)),
      todo(
        id: 'pinned one flag',
        pinned: true,
        priority: Priority.oneFlag,
        createdAt: at(1),
      ),
    ]);
    expect(
      [for (final t in sorted) t.id],
      ['pinned one flag', 'pinned new', 'pinned old', 'two flags', 'new'],
    );
  });

  group('inbox order', () {
    List<String> order(List<Todo> todos) => [
      for (final t in inboxOrder(todos)) t.id,
    ];
    DateTime at(int hour) => DateTime.utc(2026, 12, 25, hour);

    test('puts more flags first, then newest first', () {
      expect(
        order([
          todo(id: 'none-old', createdAt: at(1)),
          todo(id: 'two-old', priority: Priority.twoFlags, createdAt: at(2)),
          todo(id: 'none-new', createdAt: at(9)),
          todo(id: 'one', priority: Priority.oneFlag, createdAt: at(8)),
          todo(id: 'two-new', priority: Priority.twoFlags, createdAt: at(3)),
        ]),
        ['two-new', 'two-old', 'one', 'none-new', 'none-old'],
      );
    });

    test('is the same every time when times are equal', () {
      final todos = [todo(id: 'c'), todo(id: 'a'), todo(id: 'b')];
      expect(order(todos), order(todos.reversed.toList()));
    });

    test('ignores due dates', () {
      expect(
        order([
          todo(id: 'due', dueDate: Day(2020, 1, 1), createdAt: at(1)),
          todo(id: 'newer', createdAt: at(2)),
        ]),
        ['newer', 'due'],
      );
    });

    test('handles an empty list and leaves the given list alone', () {
      expect(order([]), isEmpty);
      final given = List<Todo>.unmodifiable([
        todo(id: 'old', createdAt: at(1)),
        todo(id: 'new', createdAt: at(2)),
      ]);
      expect(order(given), ['new', 'old']);
    });
  });

  group('overdue', () {
    final today = Day(2027, 1, 1);

    test('only when the due date is before today', () {
      expect(todo(dueDate: Day(2026, 12, 31)).isOverdue(today), isTrue);
      expect(todo(dueDate: today).isOverdue(today), isFalse);
      expect(todo(dueDate: Day(2027, 1, 2)).isOverdue(today), isFalse);
    });

    test('never without a due date or when archived', () {
      expect(todo().isOverdue(today), isFalse);
      expect(
        todo(archived: true, dueDate: Day(2026, 12, 31)).isOverdue(today),
        isFalse,
      );
    });
  });
}
