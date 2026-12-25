import 'day.dart';
import 'item.dart';

/// How far along a strategy is. In the order they are shown.
enum StrategyStatus {
  trying,
  notTried,

  /// Tried and finished with. A closed strategy is always archived.
  closed,
}

/// How a strategy went.
enum StrategyOutcome { worked, didNotWork, mixed }

/// One approach to a goal, with a record of how it went.
class Strategy extends FlaggedItem {
  const Strategy({
    required super.id,
    required this.goalId,
    required super.title,
    required this.status,
    required this.outcome,
    required this.notes,
    required super.priority,
    required this.checkInDate,
    required super.archived,
    required super.createdAt,
    required super.lastEditedAt,
  });

  final String goalId;
  final StrategyStatus status;

  /// Can be given at any status, like [notes].
  final StrategyOutcome? outcome;
  final String? notes;

  /// A day to look at how it is going, not a deadline.
  final Day? checkInDate;

  /// Whether to point out the check-in. Never for an archived strategy.
  bool isCheckInDue(Day today) => !archived && hasArrived(checkInDate, today);

  @override
  Object get fields => (
    id,
    goalId,
    title,
    status,
    outcome,
    notes,
    priority,
    checkInDate,
    archived,
    createdAt,
    lastEditedAt,
  );
}

/// [text] without space at both ends, or null if nothing is left.
String? cleanNotes(String text) {
  final notes = text.trim();
  return notes.isEmpty ? null : notes;
}

/// [strategies] in the order they are shown: trying before not tried, then most
/// flags first, then newest first.
List<Strategy> strategyOrder(Iterable<Strategy> strategies) =>
    [...strategies]..sort((a, b) {
      final byStatus = a.status.index.compareTo(b.status.index);
      return byStatus != 0 ? byStatus : compareFlagged(a, b);
    });
