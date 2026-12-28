import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'data/app_database.dart';
import 'data/drift_database_status_data_access.dart';
import 'data/drift_goal_data_access.dart';
import 'data/drift_note_data_access.dart';
import 'data/drift_project_data_access.dart';
import 'data/drift_routine_data_access.dart';
import 'data/drift_settings_data_access.dart';
import 'data/drift_shortlist_data_access.dart';
import 'data/drift_strategy_data_access.dart';
import 'data/drift_subtask_data_access.dart';
import 'data/drift_todo_data_access.dart';
import 'data/example_data.dart';
import 'ui/home_page.dart';
import 'ui/startup_check.dart';

void main() {
  final database = AppDatabase();
  runApp(
    MaterialApp(
      title: 'Collector',
      home: StartupCheck(
        dataAccess: DriftDatabaseStatusDataAccess(database),
        child: HomePage(
          todos: DriftTodoDataAccess(database),
          goals: DriftGoalDataAccess(database),
          strategies: DriftStrategyDataAccess(database),
          projects: DriftProjectDataAccess(database),
          subtasks: DriftSubtaskDataAccess(database),
          routines: DriftRoutineDataAccess(database),
          notes: DriftNoteDataAccess(database),
          shortlist: DriftShortlistDataAccess(database),
          settings: DriftSettingsDataAccess(database),
        ),
      ),
    ),
  );
  // Every build except a release one is the development version, Collector Dev.
  unawaited(addExamples(database, development: !kReleaseMode));
}
