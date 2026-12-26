import 'package:drift/drift.dart';

import '../domain/pin_limit.dart';
import '../domain/shortlist.dart';
import 'app_database.dart';

/// The settings that are whole numbers.
enum NumberSetting {
  maxPins('max_pins', defaultMaxPins, isValidMaxPins),
  decayDays('default_decay_days', defaultDecayDays, isValidDecayDays);

  const NumberSetting(this.savedName, this.defaultValue, this.isValid);

  /// The name it is saved under.
  final String savedName;
  final int defaultValue;
  final bool Function(int) isValid;

  /// The value saved in [row], or the default if there is none or it is not
  /// valid.
  int _parse(SettingRow? row) => switch (int.tryParse(row?.value ?? '')) {
    final value? when isValid(value) => value,
    _ => defaultValue,
  };
}

extension NumberSettings on AppDatabase {
  Future<int> readNumber(NumberSetting setting) async =>
      setting._parse(await _row(setting).getSingleOrNull());

  Stream<int> watchNumber(NumberSetting setting) =>
      _row(setting).watchSingleOrNull().map(setting._parse);

  /// Saves [value], which must be valid.
  Future<void> saveNumber(NumberSetting setting, int value) => into(settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(name: setting.savedName, value: '$value'),
      );

  SimpleSelectStatement<$SettingsTable, SettingRow> _row(
    NumberSetting setting,
  ) => select(settings)..where((s) => s.name.equals(setting.savedName));
}
