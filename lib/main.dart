import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'data/app_database.dart';
import 'data/drift_database_status_data_access.dart';
import 'data/example_todos.dart';
import 'ui/status_page.dart';

void main() {
  final database = AppDatabase();
  runApp(
    MaterialApp(
      title: 'Collector',
      home: StatusPage(dataAccess: DriftDatabaseStatusDataAccess(database)),
    ),
  );
  // Every build except a release one is the development version, Collector Dev.
  unawaited(addExampleTodos(database, development: !kReleaseMode));
}
