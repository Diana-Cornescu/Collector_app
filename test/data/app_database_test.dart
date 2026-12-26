import 'dart:io';

import 'package:collector/data/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory folder;
  late File file;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('collector_test');
    file = File('${folder.path}/collector.sqlite');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<int> pragma(AppDatabase db, String name) async {
    final row = await db.customSelect('PRAGMA $name').getSingle();
    return row.data.values.single as int;
  }

  test('creates the file at version 8 when none exists', () async {
    expect(file.existsSync(), isFalse);
    final db = AppDatabase(NativeDatabase(file));
    expect(await pragma(db, 'user_version'), 8);
    await db.close();
    expect(file.existsSync(), isTrue);
  });

  test('keeps its contents after closing and reopening', () async {
    final first = AppDatabase(NativeDatabase(file));
    await first.customStatement('CREATE TABLE probe (value TEXT)');
    await first.customStatement("INSERT INTO probe VALUES ('kept')");
    await first.close();

    final second = AppDatabase(NativeDatabase(file));
    final row = await second
        .customSelect('SELECT value FROM probe')
        .getSingle();
    expect(row.read<String>('value'), 'kept');
    expect(await pragma(second, 'user_version'), 8);
    await second.close();
  });

  test('enforces foreign keys on every open', () async {
    for (var open = 1; open <= 2; open++) {
      final db = AppDatabase(NativeDatabase(file));
      expect(await pragma(db, 'foreign_keys'), 1, reason: 'open $open');
      await db.close();
    }
  });

  test('rejects a child whose parent does not exist', () async {
    final db = AppDatabase(NativeDatabase.memory());
    await db.customStatement('CREATE TABLE parent (id TEXT PRIMARY KEY)');
    await db.customStatement(
      'CREATE TABLE child (parent_id TEXT REFERENCES parent (id))',
    );
    await expectLater(
      db.customStatement("INSERT INTO child VALUES ('missing')"),
      throwsA(isA<SqliteException>()),
    );
    await db.close();
  });

  test('a damaged file fails to open and is left untouched', () async {
    final damaged = List.filled(
      4096,
      'not a database '.codeUnits,
    ).expand((bytes) => bytes).toList();
    file.writeAsBytesSync(damaged);

    final db = AppDatabase(NativeDatabase(file));
    await expectLater(
      pragma(db, 'user_version'),
      throwsA(isA<SqliteException>()),
    );
    await db.close();
    expect(file.readAsBytesSync(), damaged);
  });
}
