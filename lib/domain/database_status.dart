/// Whether the database opened.
sealed class DatabaseStatus {
  const DatabaseStatus();
}

class DatabaseReady extends DatabaseStatus {
  const DatabaseReady({required this.schemaVersion});

  final int schemaVersion;
}

class DatabaseFailed extends DatabaseStatus {
  const DatabaseFailed({required this.cause});

  /// Technical detail, for finding out what went wrong.
  final String cause;
}

abstract interface class DatabaseStatusRepository {
  /// Opens the database if needed. Reports failures instead of throwing.
  Future<DatabaseStatus> check();
}
