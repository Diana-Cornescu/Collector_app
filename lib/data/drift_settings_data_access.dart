import '../domain/pin_limit.dart';
import '../domain/settings_data_access.dart';
import 'app_database.dart';

/// The name each setting is saved under.
const _maxPins = 'max_pins';

class DriftSettingsDataAccess implements SettingsDataAccess {
  DriftSettingsDataAccess(this._db);

  final AppDatabase _db;

  @override
  Stream<int> watchMaxPins() =>
      (_db.select(_db.settings)..where((s) => s.name.equals(_maxPins)))
          .watchSingleOrNull()
          .map((row) => _parseMaxPins(row?.value));

  @override
  Future<void> setMaxPins(int limit) async {
    RangeError.checkValueInInterval(limit, lowestMaxPins, highestMaxPins);
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(name: _maxPins, value: '$limit'),
        );
  }
}

/// The limit saved as [value], or the default if there is none or it is not
/// valid.
int _parseMaxPins(String? value) => switch (int.tryParse(value ?? '')) {
  final limit? when isValidMaxPins(limit) => limit,
  _ => defaultMaxPins,
};
