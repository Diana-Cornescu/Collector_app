import 'package:collector/domain/item.dart';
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
}
