import 'package:collector/ui/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_goal_data_access.dart';
import 'fake_project_data_access.dart';
import 'fake_routine_data_access.dart';
import 'fake_settings_data_access.dart';
import 'fake_shortlist_data_access.dart';
import 'fake_strategy_data_access.dart';
import 'fake_subtask_data_access.dart';
import 'fake_todo_data_access.dart';

void main() {
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          shortlist: FakeShortlistDataAccess(),
          settings: FakeSettingsDataAccess(),
          todos: FakeTodoDataAccess(),
          goals: FakeGoalDataAccess(),
          strategies: FakeStrategyDataAccess(),
          projects: FakeProjectDataAccess(),
          subtasks: FakeSubtaskDataAccess(),
          routines: FakeRoutineDataAccess(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder tab(String name) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(name),
  );
  Finder title(String name) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(name));

  testWidgets('opens on the inbox and switches tabs', (tester) async {
    await open(tester);
    expect(title('Inbox'), findsOneWidget);
    expect(title('Goals'), findsNothing);
    await tester.tap(tab('Goals'));
    await tester.pumpAndSettle();
    expect(title('Goals'), findsOneWidget);
    expect(title('Inbox'), findsNothing);
    await tester.tap(tab('Projects'));
    await tester.pumpAndSettle();
    expect(title('Projects'), findsOneWidget);
    expect(title('Goals'), findsNothing);
    await tester.tap(tab('Routines'));
    await tester.pumpAndSettle();
    expect(title('Routines'), findsOneWidget);
    expect(title('Projects'), findsNothing);
  });

  testWidgets('settings open from every tab', (tester) async {
    await open(tester);
    for (final name in ['Inbox', 'Goals', 'Projects', 'Routines']) {
      await tester.tap(tab(name));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Open settings'));
      await tester.pumpAndSettle();
      expect(title('Settings'), findsOneWidget, reason: name);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(title(name), findsOneWidget);
    }
  });

  testWidgets('switching keeps what was typed and closes the keyboard', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'Buy mi');
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(tab('Goals'));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('Buy mi'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Get a j');
    await tester.tap(tab('Projects'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Paint th');
    await tester.tap(tab('Routines'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Do the l');

    await tester.tap(tab('Inbox'));
    await tester.pumpAndSettle();
    expect(find.text('Buy mi'), findsOneWidget);
    await tester.tap(tab('Goals'));
    await tester.pumpAndSettle();
    expect(find.text('Get a j'), findsOneWidget);
    await tester.tap(tab('Projects'));
    await tester.pumpAndSettle();
    expect(find.text('Paint th'), findsOneWidget);
    await tester.tap(tab('Routines'));
    await tester.pumpAndSettle();
    expect(find.text('Do the l'), findsOneWidget);
  });

  testWidgets('the box sits right above the keyboard', (tester) async {
    await open(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
    final height =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    final keyboardTop = height - 900 / tester.view.devicePixelRatio;
    final box = tester.getBottomLeft(find.byType(TextField)).dy;
    expect(box, inInclusiveRange(keyboardTop - 20, keyboardTop));
  });
}
