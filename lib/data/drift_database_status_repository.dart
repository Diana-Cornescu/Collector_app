import '../domain/database_status.dart';
import 'app_database.dart';

class DriftDatabaseStatusRepository implements DatabaseStatusRepository {
  DriftDatabaseStatusRepository(this._db);

  final AppDatabase _db;

  @override
  Future<DatabaseStatus> check() async {
    try {
      final row = await _db.customSelect('PRAGMA user_version').getSingle();
      return DatabaseReady(schemaVersion: row.read<int>('user_version'));
    } catch (error) {
      return DatabaseFailed(cause: '$error');
    }
  }
}
