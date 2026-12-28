import 'package:collector/domain/day.dart';
import 'package:collector/domain/goal.dart';
import 'package:collector/domain/snoozable_item.dart';
import 'package:flutter_test/flutter_test.dart';

Goal goal({
  String id = 'a',
  String title = 'Get fit',
  bool snooze = false,
  bool pinned = false,
  bool archived = false,
  DateTime? createdAt,
  int openStrategies = 0,
  int archivedStrategies = 0,
  Day? nextCheckIn,
  int linkedProjects = 0,
  int linkedNotes = 0,
}) {
  final created = createdAt ?? DateTime.utc(2026, 12, 25);
  return Goal(
    id: id,
    title: title,
    snooze: snooze,
    pinned: pinned,
    archived: archived,
    createdAt: created,
    lastEditedAt: created,
    openStrategies: openStrategies,
    archivedStrategies: archivedStrategies,
    nextCheckIn: nextCheckIn,
    linkedProjects: linkedProjects,
    linkedNotes: linkedNotes,
  );
}

void main() {
  test('goals are equal only when every field is', () {
    expect(goal(), goal());
    expect(goal().hashCode, goal().hashCode);
    for (final other in [
      goal(id: 'b'),
      goal(title: 'Other'),
      goal(snooze: true),
      goal(pinned: true),
      goal(archived: true),
      goal(createdAt: DateTime.utc(2020)),
      goal(openStrategies: 1),
      goal(archivedStrategies: 1),
      goal(nextCheckIn: Day(2026, 1, 1)),
      goal(linkedProjects: 1),
      goal(linkedNotes: 1),
    ]) {
      expect(other, isNot(goal()));
    }
  });

  test('pinned goals come first among the active and the snoozed', () {
    final goals = [
      goal(id: 'a', title: 'A'),
      goal(id: 'z', title: 'Z', pinned: true),
      goal(id: 'y', title: 'Y', pinned: true),
      goal(id: 'b', title: 'B', snooze: true),
      goal(id: 'x', title: 'X', snooze: true, pinned: true),
    ];
    final (:active, :snoozed) = snoozeOrder(goals);
    expect([for (final each in active) each.id], ['y', 'z', 'a']);
    expect([for (final each in snoozed) each.id], ['x', 'b']);
    expect(
      [for (final each in titleOrder(goals)) each.id],
      ['a', 'b', 'x', 'y', 'z'],
    );
  });

  group('goal order', () {
    (List<String> active, List<String> snoozed) order(List<Goal> goals) {
      final (:active, :snoozed) = snoozeOrder(goals);
      return ([for (final g in active) g.id], [for (final g in snoozed) g.id]);
    }

    test('is alphabetical whatever the capital letters', () {
      final (active, snoozed) = order([
        goal(id: 'c', title: 'cook more'),
        goal(id: 'b', title: 'Build savings'),
        goal(id: 'd', title: 'DANCE'),
        goal(id: 'a', title: 'a new job'),
      ]);
      expect(active, ['a', 'b', 'c', 'd']);
      expect(snoozed, isEmpty);
    });

    test('keeps snoozed goals apart, also alphabetical', () {
      final (active, snoozed) = order([
        goal(id: 'z', title: 'Z', snooze: true),
        goal(id: 'y', title: 'y'),
        goal(id: 'b', title: 'b', snooze: true),
        goal(id: 'x', title: 'X'),
      ]);
      expect(active, ['x', 'y']);
      expect(snoozed, ['b', 'z']);
    });

    test('is the same every time when titles are equal', () {
      final goals = [goal(id: 'c'), goal(id: 'a'), goal(id: 'b')];
      expect(order(goals).$1, order(goals.reversed.toList()).$1);
    });

    test('handles no goals', () {
      final (active, snoozed) = order([]);
      expect(active, isEmpty);
      expect(snoozed, isEmpty);
    });
  });

  group('a goal has a check-in due', () {
    final today = Day(2027, 1, 1);

    test('from the day itself onwards', () {
      bool due(Day day) => goal(nextCheckIn: day).isCheckInDue(today);
      expect(due(Day(2026, 12, 31)), isTrue);
      expect(due(today), isTrue);
      expect(due(Day(2027, 1, 2)), isFalse);
    });

    test('never without a date or while snoozed', () {
      expect(goal().isCheckInDue(today), isFalse);
      expect(
        goal(snooze: true, nextCheckIn: today).isCheckInDue(today),
        isFalse,
      );
    });
  });
}
