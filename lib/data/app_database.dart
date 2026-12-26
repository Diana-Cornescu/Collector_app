import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import '../domain/shortlist.dart';
import '../domain/strategy.dart';
import 'app_database.steps.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Todos,
    Goals,
    Strategies,
    Projects,
    Subtasks,
    Routines,
    Settings,
    Shortlist,
    Notes,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Uses the app's own database file unless given another [executor].
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'collector',
              native: DriftNativeOptions(
                // The Windows version is only for development, so its data
                // stays in the project folder, where Git ignores it.
                databaseDirectory: Platform.isWindows
                    ? () async => Directory('dev_data').absolute
                    : null,
              ),
            ),
      );

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.todos);
        await m.createTable(schema.draftCapture);
      },
      from2To3: (m, schema) async {
        await m.createTable(schema.goals);
        await m.createTable(schema.strategies);
        await m.create(schema.strategiesGoalId);
      },
      from3To4: (m, _) async {
        await m.deleteTable('draft_capture');
      },
      from4To5: (m, schema) async {
        await m.createTable(schema.projects);
        await m.createTable(schema.subtasks);
        await m.create(schema.projectsGoalId);
        await m.create(schema.subtasksProjectId);
      },
      from5To6: (m, schema) async {
        await m.createTable(schema.routines);
      },
      from6To7: (m, schema) async {
        await m.addColumn(schema.todos, schema.todos.pinned);
        await m.addColumn(schema.goals, schema.goals.pinned);
        await m.addColumn(schema.projects, schema.projects.pinned);
        await m.addColumn(schema.routines, schema.routines.pinned);
        await m.createTable(schema.settings);
      },
      from7To8: (m, schema) async {
        await m.createTable(schema.shortlist);
      },
      from8To9: (m, schema) async {
        await m.createTable(schema.notes);
        await m.create(schema.notesGoalId);
        await m.create(schema.notesProjectId);
      },
    ),
    beforeOpen: (_) async {
      // SQLite ignores foreign keys unless asked, on every connection.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
