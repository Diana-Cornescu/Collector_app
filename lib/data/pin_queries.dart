import 'package:drift/drift.dart';

import '../domain/pin_limit.dart';
import 'app_database.dart';
import 'tables.dart';

/// The name the pin limit is saved under.
const maxPinsSetting = 'max_pins';

/// What both pinning and changing the limit need to know.
extension PinQueries on AppDatabase {
  Future<int> readMaxPins() async =>
      _parseMaxPins(await _maxPinsRow.getSingleOrNull());

  Stream<int> watchMaxPins() =>
      _maxPinsRow.watchSingleOrNull().map(_parseMaxPins);

  SimpleSelectStatement<$SettingsTable, SettingRow> get _maxPinsRow =>
      select(settings)..where((s) => s.name.equals(maxPinsSetting));

  /// How many items in [table] are pinned, leaving out archived ones.
  Future<int> countPins(TableInfo<PinTable, Object?> table) async {
    final columns = table.asDslTable;
    final count = countAll(filter: columns.pinned & columns.archived.not());
    final row = await (selectOnly(table)..addColumns([count])).getSingle();
    return row.read(count)!;
  }
}

/// The limit saved in [row], or the default if there is none or it is not
/// valid.
int _parseMaxPins(SettingRow? row) => switch (int.tryParse(row?.value ?? '')) {
  final limit? when isValidMaxPins(limit) => limit,
  _ => defaultMaxPins,
};
