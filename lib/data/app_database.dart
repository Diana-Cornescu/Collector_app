import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DriftDatabase()
class AppDatabase extends _$AppDatabase {
  /// Uses the app's own database file unless given another [executor].
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'collector'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) async {
      // SQLite ignores foreign keys unless asked, on every connection.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
