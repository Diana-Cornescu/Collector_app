import 'package:collector/domain/item.dart';
import 'package:collector/ui/edit_item_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_item_data_access.dart';

/// An item whose title can be blank. It then goes by another name.
class _Thing extends Item {
  const _Thing({required super.title, super.archived = false})
    : super(id: 'a', createdAt: _time, lastEditedAt: _time);

  static const _time = _Time();

  @override
  String get name => title.isEmpty ? 'Other name' : title;

  @override
  Object get fields => (id, title, archived);
}

/// A time that can be constant, for items whose times do not matter.
class _Time implements DateTime {
  const _Time();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeThings extends FakeItemDataAccess<_Thing> {
  _FakeThings(super.items);

  @override
  Future<void> archive(String id) async =>
      save(_Thing(title: this[id]!.title, archived: true));

  @override
  Future<void> putBack(String id, {bool undo = false}) async =>
      save(_Thing(title: this[id]!.title));
}

void main() {
  late _FakeThings things;
  late List<String> saved;

  final titleBox = find.byType(TextField).first;
  final save = find.widgetWithText(FilledButton, 'Save');

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens the edit page of [thing] from an empty page.
  Future<void> open(
    WidgetTester tester,
    _Thing thing, {
    bool titleOptional = true,
    bool fieldsSuffice = true,
    bool fieldsChanged = false,
  }) async {
    things = _FakeThings([thing]);
    saved = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => openEditPage(
                context,
                EditItemPage(
                  type: 'thing',
                  item: thing,
                  items: things,
                  titleOptional: titleOptional,
                  fieldsSuffice: fieldsSuffice,
                  fields: const TextField(key: Key('text')),
                  fieldsChanged: fieldsChanged,
                  onSave: (title) async => saved.add(title),
                ),
                undo: (_) => things.putBack('a', undo: true),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tap(tester, find.text('Open'));
  }

  bool canSave(WidgetTester tester) =>
      tester.widget<FilledButton>(save).onPressed != null;

  group('an optional title', () {
    testWidgets('says so and can be removed', (tester) async {
      await open(tester, const _Thing(title: 'Seeds'));
      expect(find.text('Title (optional)'), findsOneWidget);
      expect(canSave(tester), isFalse, reason: 'nothing has changed');
      await tester.enterText(titleBox, '  ');
      await tester.pump();
      expect(find.text('A thing needs a title'), findsNothing);
      await tap(tester, save);
      expect(cleanTitle(saved.single), isEmpty);
    });

    testWidgets('can be added', (tester) async {
      await open(tester, const _Thing(title: ''));
      expect(canSave(tester), isFalse);
      await tester.enterText(titleBox, 'Seeds');
      await tester.pump();
      await tap(tester, save);
      expect(saved, ['Seeds']);
    });

    testWidgets('spaces alone are not a change', (tester) async {
      await open(tester, const _Thing(title: ''));
      await tester.enterText(titleBox, '   ');
      await tester.pump();
      expect(canSave(tester), isFalse);
    });

    testWidgets('is needed when the fields do not hold enough', (tester) async {
      await open(
        tester,
        const _Thing(title: 'Seeds'),
        fieldsSuffice: false,
        fieldsChanged: true,
      );
      expect(canSave(tester), isTrue);
      await tester.enterText(titleBox, ' ');
      await tester.pump();
      expect(canSave(tester), isFalse);
    });

    testWidgets('Enter moves on to the next box', (tester) async {
      await open(tester, const _Thing(title: ''));
      await tester.showKeyboard(titleBox);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      final next = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const Key('text')),
          matching: find.byType(EditableText),
        ),
      );
      expect(next.focusNode.hasFocus, isTrue);
    });
  });

  group('a required title', () {
    testWidgets('cannot be blank, whatever the fields hold', (tester) async {
      await open(
        tester,
        const _Thing(title: 'Seeds'),
        titleOptional: false,
        fieldsChanged: true,
      );
      expect(find.text('Title'), findsOneWidget);
      expect(canSave(tester), isTrue);
      await tester.enterText(titleBox, ' ');
      await tester.pump();
      expect(find.text('A thing needs a title'), findsOneWidget);
      expect(canSave(tester), isFalse);
    });

    testWidgets('Enter closes the keyboard', (tester) async {
      await open(tester, const _Thing(title: 'Seeds'), titleOptional: false);
      await tester.showKeyboard(titleBox);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(tester.testTextInput.isVisible, isFalse);
    });
  });

  group('without a title, the messages use the name', () {
    testWidgets('when archiving', (tester) async {
      await open(tester, const _Thing(title: ''));
      await tap(tester, find.byTooltip('Archive'));
      expect(find.text('Archived: Other name'), findsOneWidget);
    });

    testWidgets('when putting back', (tester) async {
      await open(tester, const _Thing(title: '', archived: true));
      await tap(tester, find.byTooltip('Put back'));
      expect(find.text('Put back: Other name'), findsOneWidget);
    });

    testWidgets('when deleting, also in the window', (tester) async {
      await open(tester, const _Thing(title: ''));
      await tap(tester, find.byTooltip('Delete'));
      expect(find.textContaining('Other name'), findsOneWidget);
      await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
      expect(find.text('Deleted: Other name'), findsOneWidget);
      expect(things['a'], isNull);
    });
  });

  testWidgets('an item goes by its title unless its type says otherwise', (
    tester,
  ) async {
    await open(tester, const _Thing(title: 'Seeds'));
    await tap(tester, find.byTooltip('Archive'));
    expect(find.text('Archived: Seeds'), findsOneWidget);
  });
}
