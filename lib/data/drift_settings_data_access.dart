import '../domain/pin_limit.dart';
import '../domain/settings_data_access.dart';
import '../domain/shortlist.dart';
import 'app_database.dart';
import 'number_settings.dart';
import 'pin_queries.dart';

class DriftSettingsDataAccess implements SettingsDataAccess {
  DriftSettingsDataAccess(this._db);

  final AppDatabase _db;

  @override
  Stream<int> watchMaxPins() => _db.watchNumber(NumberSetting.maxPins);

  @override
  Future<void> setMaxPins(int limit) async {
    RangeError.checkValueInInterval(limit, lowestMaxPins, highestMaxPins);
    await _db.transaction(() async {
      final full = [
        for (final type in PinnableType.values)
          if (await _countPins(type) > limit) type,
      ];
      if (full.isNotEmpty) throw TooManyPins(full);
      await _db.saveNumber(NumberSetting.maxPins, limit);
    });
  }

  @override
  Stream<int> watchDecayDays() => _db.watchNumber(NumberSetting.decayDays);

  @override
  Future<void> setDecayDays(int days) async {
    RangeError.checkValueInInterval(days, lowestDecayDays, highestDecayDays);
    await _db.saveNumber(NumberSetting.decayDays, days);
  }

  Future<int> _countPins(PinnableType type) => _db.countPins(switch (type) {
    PinnableType.todo => _db.todos,
    PinnableType.goal => _db.goals,
    PinnableType.project => _db.projects,
    PinnableType.routine => _db.routines,
  });
}
