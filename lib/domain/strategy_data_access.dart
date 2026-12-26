import 'day.dart';
import 'item.dart';
import 'priority.dart';
import 'strategy.dart';

/// A goal's strategies: the open ones in the order they are shown, and the
/// archived ones with the latest change first.
typedef GoalStrategies = ({List<Strategy> open, List<Strategy> archived});

/// Saves and loads strategies.
abstract interface class StrategyDataAccess implements ItemDataAccess {
  /// The strategies of one goal. Emits them again after every change.
  Stream<GoalStrategies> watchGoal(String goalId);

  /// Adds a strategy that is not tried yet. Throws an [ArgumentError] if the
  /// title is blank.
  Future<void> add(String goalId, String title);

  /// Saves every field. Closing a strategy also archives it. Throws an
  /// [ArgumentError] if the title is blank.
  Future<void> edit(
    String id, {
    required String title,
    required StrategyStatus status,
    required StrategyOutcome? outcome,
    required String notes,
    required Priority priority,
    required Day? checkInDate,
  });

  /// Takes a strategy out of the archive. A closed one becomes trying, or
  /// [status] if that is given, to undo closing it.
  @override
  Future<void> putBack(String id, {StrategyStatus status, bool undo = false});
}
