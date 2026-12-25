import 'dart:async';

import 'package:collector/domain/database_status.dart';
import 'package:collector/ui/startup_check.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Stands in for the real data access, so these tests need no database.
class FakeDataAccess implements DatabaseStatusDataAccess {
  // Late, so it is created inside the test and follows the test clock.
  late final result = Completer<DatabaseStatus>();
  int checks = 0;

  @override
  Future<DatabaseStatus> check() {
    checks++;
    return result.future;
  }
}

void main() {
  late FakeDataAccess dataAccess;
  setUp(() => dataAccess = FakeDataAccess());

  Future<void> open(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: StartupCheck(dataAccess: dataAccess, child: const Text('the app')),
    ),
  );

  testWidgets('shows progress while the database opens', (tester) async {
    await open(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('the app'), findsNothing);
  });

  testWidgets('shows the app once the database is ready', (tester) async {
    await open(tester);
    dataAccess.result.complete(const DatabaseReady(schemaVersion: 2));
    await tester.pumpAndSettle();
    expect(find.text('the app'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows a readable message and the cause on failure', (
    tester,
  ) async {
    await open(tester);
    dataAccess.result.complete(const DatabaseFailed(cause: 'disk is full'));
    await tester.pumpAndSettle();
    expect(find.text('The database could not be opened'), findsOneWidget);
    expect(find.text('disk is full'), findsOneWidget);
    expect(find.text('the app'), findsNothing);
  });

  testWidgets('a very long cause does not overflow the page', (tester) async {
    await open(tester);
    dataAccess.result.complete(DatabaseFailed(cause: 'long cause ' * 1000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('checks once, even when the page is redrawn', (tester) async {
    await open(tester);
    await open(tester);
    expect(dataAccess.checks, 1);
  });
}
