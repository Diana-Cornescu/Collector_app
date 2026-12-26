/// How many items of one type can be pinned, until the user changes it.
const defaultMaxPins = 4;

/// The limits the user can choose from.
const lowestMaxPins = 1;
const highestMaxPins = 10;

/// Whether [limit] is one the user can choose.
bool isValidMaxPins(int limit) =>
    limit >= lowestMaxPins && limit <= highestMaxPins;
