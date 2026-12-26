import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/subtask.dart';
import 'package:flutter_test/flutter_test.dart';

Subtask subtask({
  String id = 'a',
  String projectId = 'project',
  String title = 'Measure the wall',
  bool done = false,
  Day? dueDate,
  Priority priority = Priority.none,
  bool archived = false,
  DateTime? createdAt,
}) {
  final created = createdAt ?? DateTime.utc(2026, 12, 25);
  return Subtask(
    id: id,
    projectId: projectId,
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
  test('subtasks are equal only when every field is', () {
    expect(subtask(), subtask());
    expect(subtask().hashCode, subtask().hashCode);
    for (final other in [
      subtask(id: 'b'),
      subtask(projectId: 'other'),
      subtask(title: 'Other'),
      subtask(done: true),
      subtask(dueDate: Day(2026, 1, 1)),
      subtask(priority: Priority.oneFlag),
      subtask(archived: true),
      subtask(createdAt: DateTime.utc(2020)),
    ]) {
      expect(other, isNot(subtask()));
    }
  });

  group('subtask order', () {
    List<String> order(List<Subtask> subtasks) => [
      for (final s in subtaskOrder(subtasks)) s.id,
    ];
    DateTime at(int hour) => DateTime.utc(2026, 12, 25, hour);

    test('puts more flags first, then the first added', () {
      expect(
        order([
          subtask(id: 'none-2', createdAt: at(9)),
          subtask(id: 'two-2', priority: Priority.twoFlags, createdAt: at(3)),
          subtask(id: 'none-1', createdAt: at(1)),
          subtask(id: 'one', priority: Priority.oneFlag, createdAt: at(8)),
          subtask(id: 'two-1', priority: Priority.twoFlags, createdAt: at(2)),
        ]),
        ['two-1', 'two-2', 'one', 'none-1', 'none-2'],
      );
    });

    test('is the same every time when times are equal', () {
      final subtasks = [subtask(id: 'c'), subtask(id: 'a'), subtask(id: 'b')];
      expect(order(subtasks), order(subtasks.reversed.toList()));
    });

    test('ignores due dates', () {
      expect(
        order([
          subtask(id: 'due', dueDate: Day(2020, 1, 1), createdAt: at(2)),
          subtask(id: 'older', createdAt: at(1)),
        ]),
        ['older', 'due'],
      );
    });

    test('handles no subtasks', () => expect(order([]), isEmpty));
  });

  test('a subtask is overdue only from the day after its due date', () {
    final today = Day(2027, 1, 1);
    expect(subtask(dueDate: Day(2026, 12, 31)).isOverdue(today), isTrue);
    expect(subtask(dueDate: today).isOverdue(today), isFalse);
    expect(subtask(dueDate: Day(2027, 1, 2)).isOverdue(today), isFalse);
    expect(subtask().isOverdue(today), isFalse);
  });
}
