import 'dart:convert';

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
    archived: archived,
    createdAt: created,
    lastEditedAt: created,
  );
}

void main() {
  group('JSON', () {
    test('keeps every field', () {
      final original = Todo(
        id: 'a',
        title: 'Return “library” books 📚',
        done: true,
        dueDate: Day(2026, 12, 28),
        priority: Priority.twoFlags,
        archived: true,
        createdAt: DateTime.utc(2026, 12, 25, 10, 30, 0, 123),
        lastEditedAt: DateTime.utc(2026, 12, 26, 8),
      );
      expect(original.toJson(), {
        'id': 'a',
        'title': 'Return “library” books 📚',
        'done': true,
        'due_date': '2026-12-28',
        'priority': 2,
        'archived': true,
        'created_at': '2026-12-25T10:30:00.123Z',
        'last_edited_at': '2026-12-26T08:00:00.000Z',
      });
      final text = jsonEncode(original.toJson());
      expect(Todo.fromJson(jsonDecode(text) as Map<String, Object?>), original);
    });

    test('works without a due date or flags', () {
      final original = todo();
      expect(original.toJson()['due_date'], isNull);
      expect(original.toJson()['priority'], 0);
      expect(Todo.fromJson(original.toJson()), original);
      expect(
        Todo.fromJson(original.toJson()..remove('due_date')),
        original,
        reason: 'the key may be left out',
      );
    });

    test('refuses a priority that does not exist', () {
      for (final priority in [-1, 3]) {
        expect(
          () => Todo.fromJson(todo().toJson()..['priority'] = priority),
          throwsFormatException,
        );
      }
    });
  });

  test('to-dos are equal only when every field is', () {
    expect(todo(), todo());
    expect(todo().hashCode, todo().hashCode);
    for (final other in [
      todo(id: 'b'),
      todo(title: 'Other'),
      todo(done: true),
      todo(dueDate: Day(2026, 1, 1)),
      todo(priority: Priority.oneFlag),
      todo(archived: true),
      todo(createdAt: DateTime.utc(2020)),
    ]) {
      expect(other, isNot(todo()));
    }
  });

  group('title clean-up', () {
    test('removes spaces at both ends only', () {
      expect(cleanTitle('  buy  milk \t'), 'buy  milk');
    });

    test('gives an empty title for blank text', () {
      for (final text in ['', '   ', '\n', ' \r\n\t ']) {
        expect(cleanTitle(text), isEmpty);
      }
    });

    test('turns line breaks into single spaces', () {
      expect(
        cleanTitle('milk\neggs\r\nbread\n\nsalt\n'),
        'milk eggs bread salt',
      );
    });

    test('keeps very long text whole', () {
      final long = 'word ' * 20000;
      expect(cleanTitle(long), long.trimRight());
    });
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

    test('never without a due date', () {
      expect(todo().isOverdue(today), isFalse);
    });
  });
}
