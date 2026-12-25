import 'package:material_ui/material_ui.dart';

import 'data/app_database.dart';
import 'data/drift_database_status_data_access.dart';
import 'ui/status_page.dart';

void main() {
  final database = AppDatabase();
  runApp(
    MaterialApp(
      title: 'Collector',
      home: StatusPage(dataAccess: DriftDatabaseStatusDataAccess(database)),
    ),
  );
}
