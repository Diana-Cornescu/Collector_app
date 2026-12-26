import '../domain/pin_limit.dart';
import '../domain/settings_data_access.dart';
import 'app_database.dart';
import 'pin_queries.dart';

class DriftSettingsDataAccess implements SettingsDataAccess {
  DriftSettingsDataAccess(this._db);

  final AppDatabase _db;

  @override
  Stream<int> watchMaxPins() => _db.watchMaxPins();

  @override
  Future<void> setMaxPins(int limit) async {
    RangeError.checkValueInInterval(limit, lowestMaxPins, highestMaxPins);
    await _db.transaction(() async {
      final full = [
        for (final type in PinnableType.values)
          if (await _countPins(type) > limit) type,
      ];
      if (full.isNotEmpty) throw TooManyPins(full);
      await _db
          .into(_db.settings)
          .insertOnConflictUpdate(
            SettingsCompanion.insert(name: maxPinsSetting, value: '$limit'),
          );
    });
  }

  Future<int> _countPins(PinnableType type) => _db.countPins(switch (type) {
    PinnableType.todo => _db.todos,
    PinnableType.goal => _db.goals,
    PinnableType.project => _db.projects,
    PinnableType.routine => _db.routines,
  });
}
