import 'package:collector/domain/item.dart';
import 'package:collector/domain/note.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('title clean-up', () {
    test('removes spaces at both ends only', () {
      expect(cleanTitle('  buy  milk \t'), 'buy  milk');
    });

    test('gives an empty title for blank text', () {
      for (final text in ['', '   ', '\n', ' \r\n\t ']) {
        expect(cleanTitle(text), isEmpty);
      }
    });

    test('turns line breaks into single spaces', () {
      expect(
        cleanTitle('milk\neggs\r\nbread\n\nsalt\n'),
        'milk eggs bread salt',
      );
    });

    test('keeps very long text whole', () {
      final long = 'word ' * 20000;
      expect(cleanTitle(long), long.trimRight());
    });
  });

  test('latest first keeps a steady order for the same moment', () {
    Note changed(String id, int day) => Note(
      id: id,
      title: id,
      content: '',
      place: null,
      archived: true,
      createdAt: DateTime.utc(2026),
      lastEditedAt: DateTime.utc(2026, 12, day),
    );
    final items = [changed('c', 1), changed('b', 2), changed('a', 1)];
    expect([for (final item in latestFirst(items)) item.id], ['b', 'a', 'c']);
    expect([for (final item in items) item.id], ['c', 'b', 'a']);
  });
}
