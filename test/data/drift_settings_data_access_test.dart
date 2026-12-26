import 'dart:io';

import 'package:collector/data/app_database.dart';
import 'package:collector/data/drift_settings_data_access.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftSettingsDataAccess settings;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    settings = DriftSettingsDataAccess(db);
  });
  tearDown(() => db.close());

  Future<int> maxPins() => settings.watchMaxPins().first;

  test('the pin limit is 4 until it is changed', () async {
    expect(await maxPins(), 4);
    expect(await db.select(db.settings).get(), isEmpty);
  });

  test('changing the pin limit replaces the earlier one', () async {
    await settings.setMaxPins(6);
    expect(await maxPins(), 6);
    await settings.setMaxPins(5);
    expect(await maxPins(), 5);
    final row = await db.select(db.settings).getSingle();
    expect((row.name, row.value), ('max_pins', '5'));
  });

  test('the pin limit can be 1 to 10 and nothing else', () async {
    for (final limit in [1, 10]) {
      await settings.setMaxPins(limit);
      expect(await maxPins(), limit);
    }
    for (final limit in [-1, 0, 11]) {
      await expectLater(
        settings.setMaxPins(limit),
        throwsRangeError,
        reason: '$limit',
      );
    }
    expect(await maxPins(), 10);
  });

  test('a saved limit that is not valid counts as the default', () async {
    for (final value in ['many', '4.5', '0', '11', '-2']) {
      await db.customStatement(
        "INSERT OR REPLACE INTO settings VALUES ('max_pins', '$value')",
      );
      expect(await maxPins(), 4, reason: value);
    }
    await settings.setMaxPins(7);
    expect(await maxPins(), 7);
  });

  test('other settings do not affect the pin limit', () async {
    await db.customStatement("INSERT INTO settings VALUES ('other', '9')");
    expect(await maxPins(), 4);
    await settings.setMaxPins(3);
    expect(await db.select(db.settings).get(), hasLength(2));
  });

  test('the live limit updates after every change', () async {
    final seen = <int>[];
    final listening = settings.watchMaxPins().listen(seen.add);
    await pumpEventQueue();
    await settings.setMaxPins(5);
    await pumpEventQueue();
    await settings.setMaxPins(2);
    await pumpEventQueue();
    expect(seen, [4, 5, 2]);
    await listening.cancel();
  });

  test('the limit is still there after closing and reopening', () async {
    final folder = Directory.systemTemp.createTempSync('collector_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/collector.sqlite');

    await db.close();
    db = AppDatabase(NativeDatabase(file));
    await DriftSettingsDataAccess(db).setMaxPins(8);
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    settings = DriftSettingsDataAccess(db);
    expect(await maxPins(), 8);
  });
}
