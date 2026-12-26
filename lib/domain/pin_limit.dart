/// How many items of one type can be pinned, until the user changes it.
const defaultMaxPins = 4;

/// The limits the user can choose from.
const lowestMaxPins = 1;
const highestMaxPins = 10;

/// Whether [limit] is one the user can choose.
bool isValidMaxPins(int limit) =>
    limit >= lowestMaxPins && limit <= highestMaxPins;

/// The types that can be pinned, in the order of their pages. Each has its own
/// count of pins, and all have the same limit.
enum PinnableType { todo, goal, project, routine }

/// Thrown when pinning one more item would pass the [limit].
class PinLimitReached implements Exception {
  const PinLimitReached(this.limit);

  final int limit;

  @override
  String toString() => 'Only $limit can be pinned';
}

/// Thrown when a new limit is lower than the number of pins of these [types].
class TooManyPins implements Exception {
  const TooManyPins(this.types);

  final List<PinnableType> types;

  @override
  String toString() =>
      'Too many pins: ${types.map((type) => type.name).join(', ')}';
}
