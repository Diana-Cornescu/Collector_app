import 'dart:async';

import 'package:collector/domain/database_status.dart';
import 'package:collector/ui/status_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Stands in for the real repository, so these tests need no database.
class FakeRepository implements DatabaseStatusRepository {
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
  late FakeRepository repository;
  setUp(() => repository = FakeRepository());

  Future<void> open(WidgetTester tester) =>
      tester.pumpWidget(MaterialApp(home: StatusPage(repository: repository)));

  testWidgets('shows progress while the database opens', (tester) async {
    await open(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Database ready'), findsNothing);
  });

  testWidgets('shows ready and the version', (tester) async {
    await open(tester);
    repository.result.complete(const DatabaseReady(schemaVersion: 1));
    await tester.pumpAndSettle();
    expect(find.text('Database ready'), findsOneWidget);
    expect(find.text('Version 1'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows a readable message and the cause on failure', (
    tester,
  ) async {
    await open(tester);
    repository.result.complete(const DatabaseFailed(cause: 'disk is full'));
    await tester.pumpAndSettle();
    expect(find.text('The database could not be opened'), findsOneWidget);
    expect(find.text('disk is full'), findsOneWidget);
    expect(find.text('Database ready'), findsNothing);
  });

  testWidgets('a very long cause does not overflow the page', (tester) async {
    await open(tester);
    repository.result.complete(DatabaseFailed(cause: 'long cause ' * 1000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('checks once, even when the page is redrawn', (tester) async {
    await open(tester);
    await open(tester);
    expect(repository.checks, 1);
  });
}
