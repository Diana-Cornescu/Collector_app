import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:collector/domain/strategy.dart';
import 'package:flutter_test/flutter_test.dart';

Strategy strategy({
  String id = 'a',
  String goalId = 'goal',
  String title = 'Ask friends for contacts',
  StrategyStatus status = StrategyStatus.notTried,
  StrategyOutcome? outcome,
  String? notes,
  Priority priority = Priority.none,
  Day? checkInDate,
  bool archived = false,
  DateTime? createdAt,
}) {
  final created = createdAt ?? DateTime.utc(2026, 12, 25);
  return Strategy(
    id: id,
    goalId: goalId,
    title: title,
    status: status,
    outcome: outcome,
    notes: notes,
    priority: priority,
    checkInDate: checkInDate,
    archived: archived,
    createdAt: created,
    lastEditedAt: created,
  );
}

void main() {
  test('strategies are equal only when every field is', () {
    expect(strategy(), strategy());
    expect(strategy().hashCode, strategy().hashCode);
    for (final other in [
      strategy(id: 'b'),
      strategy(goalId: 'other'),
      strategy(title: 'Other'),
      strategy(status: StrategyStatus.trying),
      strategy(outcome: StrategyOutcome.mixed),
      strategy(notes: 'Why'),
      strategy(priority: Priority.oneFlag),
      strategy(checkInDate: Day(2026, 1, 1)),
      strategy(archived: true),
      strategy(createdAt: DateTime.utc(2020)),
    ]) {
      expect(other, isNot(strategy()));
    }
  });

  group('notes clean-up', () {
    test('keeps line breaks and removes space at both ends', () {
      expect(cleanNotes(' Slow.\n\nTry again \n'), 'Slow.\n\nTry again');
    });

    test('gives nothing for blank text', () {
      for (final text in ['', '   ', ' \r\n\t ']) {
        expect(cleanNotes(text), isNull);
      }
    });
  });

  group('strategy order', () {
    List<String> order(List<Strategy> strategies) => [
      for (final s in strategyOrder(strategies)) s.id,
    ];
    DateTime at(int hour) => DateTime.utc(2026, 12, 25, hour);

    test('puts trying first, then more flags, then newest', () {
      const trying = StrategyStatus.trying;
      expect(
        order([
          strategy(id: 'not-old', createdAt: at(1)),
          strategy(id: 'not-new', createdAt: at(9)),
          strategy(id: 'not-two', priority: Priority.twoFlags),
          strategy(id: 'try-old', status: trying, createdAt: at(1)),
          strategy(id: 'try-new', status: trying, createdAt: at(2)),
          strategy(
            id: 'try-one',
            status: trying,
            priority: Priority.oneFlag,
            createdAt: at(0),
          ),
        ]),
        ['try-one', 'try-new', 'try-old', 'not-two', 'not-new', 'not-old'],
      );
    });

    test('is the same every time when everything is equal', () {
      final strategies = [
        strategy(id: 'c'),
        strategy(id: 'a'),
        strategy(id: 'b'),
      ];
      expect(order(strategies), order(strategies.reversed.toList()));
    });

    test('handles no strategies', () {
      expect(order([]), isEmpty);
    });
  });

  group('a check-in is due', () {
    final today = Day(2027, 1, 1);

    test('from the day itself onwards', () {
      bool due(Day day) => strategy(checkInDate: day).isCheckInDue(today);
      expect(due(Day(2026, 12, 31)), isTrue);
      expect(due(today), isTrue);
      expect(due(Day(2027, 1, 2)), isFalse);
    });

    test('never without a date or once archived', () {
      expect(strategy().isCheckInDue(today), isFalse);
      expect(
        strategy(checkInDate: today, archived: true).isCheckInDue(today),
        isFalse,
      );
    });
  });
}
