/// Saves and loads the settings of the app.
abstract interface class SettingsDataAccess {
  /// How many items of one type can be pinned. Emits the new limit after every
  /// change.
  Stream<int> watchMaxPins();

  /// Throws a [RangeError] if the user cannot choose this [limit].
  Future<void> setMaxPins(int limit);

  /// How many days an item stays on the shortlist, unless it has its own number.
  /// Emits the new number after every change.
  Stream<int> watchDecayDays();

  /// Throws a [RangeError] if the user cannot choose this number of [days].
  Future<void> setDecayDays(int days);
}
