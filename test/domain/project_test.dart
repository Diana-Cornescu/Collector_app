import 'package:collector/domain/day.dart';
import 'package:collector/domain/project.dart';
import 'package:collector/domain/snoozable_item.dart';
import 'package:flutter_test/flutter_test.dart';

Project project({
  String id = 'a',
  String title = 'Paint the hallway',
  LinkedGoal? goal,
  Day? endDate,
  bool snooze = false,
  bool pinned = false,
  bool archived = false,
  DateTime? createdAt,
  int openSubtasks = 0,
  int archivedSubtasks = 0,
  int linkedNotes = 0,
  Day? nextDueDate,
}) {
  final created = createdAt ?? DateTime.utc(2026, 12, 25);
  return Project(
    id: id,
    title: title,
    goal: goal,
    endDate: endDate,
    snooze: snooze,
    pinned: pinned,
    archived: archived,
    createdAt: created,
    lastEditedAt: created,
    openSubtasks: openSubtasks,
    archivedSubtasks: archivedSubtasks,
    linkedNotes: linkedNotes,
    nextDueDate: nextDueDate,
  );
}

void main() {
  test('projects are equal only when every field is', () {
    const goal = (id: 'g', title: 'Get fit', archived: false);
    expect(
      project(goal: goal),
      project(goal: (id: 'g', title: 'Get fit', archived: false)),
    );
    expect(project().hashCode, project().hashCode);
    for (final other in [
      project(id: 'b'),
      project(title: 'Other'),
      project(goal: goal),
      project(endDate: Day(2026, 1, 1)),
      project(snooze: true),
      project(pinned: true),
      project(archived: true),
      project(createdAt: DateTime.utc(2020)),
      project(openSubtasks: 1),
      project(archivedSubtasks: 1),
      project(linkedNotes: 1),
      project(nextDueDate: Day(2026, 1, 1)),
    ]) {
      expect(other, isNot(project()));
    }
  });

  test('pinned projects come first among the active and the snoozed', () {
    final projects = [
      project(id: 'a', title: 'A'),
      project(id: 'z', title: 'Z', pinned: true),
      project(id: 'y', title: 'Y', pinned: true),
      project(id: 'b', title: 'B', snooze: true),
      project(id: 'x', title: 'X', snooze: true, pinned: true),
    ];
    final (:active, :snoozed) = snoozeOrder(projects);
    expect([for (final each in active) each.id], ['y', 'z', 'a']);
    expect([for (final each in snoozed) each.id], ['x', 'b']);
    expect(
      [for (final each in titleOrder(projects)) each.id],
      ['a', 'b', 'x', 'y', 'z'],
    );
  });

  test('projects are alphabetical, with snoozed ones apart', () {
    final (:active, :snoozed) = snoozeOrder([
      project(id: 'z', title: 'Z', snooze: true),
      project(id: 'c', title: 'cook book'),
      project(id: 'a', title: 'a', snooze: true),
      project(id: 'b', title: 'Build a shelf'),
    ]);
    expect([for (final p in active) p.id], ['b', 'c']);
    expect([for (final p in snoozed) p.id], ['a', 'z']);
  });

  final today = Day(2027, 1, 1);
  final yesterday = Day(2026, 12, 31);
  final tomorrow = Day(2027, 1, 2);

  group('a project is past its end date', () {
    test('only from the day after', () {
      bool past(Day day) => project(endDate: day).isPastEnd(today);
      expect(past(yesterday), isTrue);
      expect(past(today), isFalse);
      expect(past(tomorrow), isFalse);
    });

    test('never without an end date or while snoozed', () {
      expect(project(nextDueDate: yesterday).isPastEnd(today), isFalse);
      expect(
        project(snooze: true, endDate: yesterday).isPastEnd(today),
        isFalse,
      );
    });
  });

  group('a project has an overdue subtask', () {
    test('only from the day after the earliest due date', () {
      bool overdue(Day day) =>
          project(nextDueDate: day).hasOverdueSubtask(today);
      expect(overdue(yesterday), isTrue);
      expect(overdue(today), isFalse);
      expect(overdue(tomorrow), isFalse);
    });

    test('never without due dates or while snoozed', () {
      expect(project(endDate: yesterday).hasOverdueSubtask(today), isFalse);
      expect(
        project(snooze: true, nextDueDate: yesterday).hasOverdueSubtask(today),
        isFalse,
      );
    });
  });
}
