/// Saves and loads the settings of the app.
abstract interface class SettingsDataAccess {
  /// How many items of one type can be pinned. Emits the new limit after every
  /// change.
  Stream<int> watchMaxPins();

  /// Throws a [RangeError] if the user cannot choose this [limit].
  Future<void> setMaxPins(int limit);
}
