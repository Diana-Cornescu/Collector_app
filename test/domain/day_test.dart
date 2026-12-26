import 'package:collector/domain/day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('is written as YYYY-MM-DD and read back', () {
    final day = Day(2026, 3, 7);
    expect('$day', '2026-03-07');
    expect(Day.parse('2026-03-07'), day);
  });

  test('takes the calendar date of a time, at any hour', () {
    expect(Day.of(DateTime(2026, 12, 25)), Day(2026, 12, 25));
    expect(Day.of(DateTime(2026, 12, 25, 23, 59, 59)), Day(2026, 12, 25));
  });

  test('refuses text that is not a real date', () {
    for (final text in [
      '',
      'soon',
      '2026-3-7',
      '2026-02-30',
      '2026-13-01',
      '2026-00-10',
      '2026-12-25T10:00:00Z',
      ' 2026-12-25',
      '2026-12-25\n',
    ]) {
      expect(() => Day.parse(text), throwsFormatException, reason: '"$text"');
    }
    expect(() => Day(2026, 2, 30), throwsArgumentError);
  });

  test('accepts 29 February in leap years only', () {
    expect('${Day.parse('2028-02-29')}', '2028-02-29');
    expect(() => Day.parse('2027-02-29'), throwsFormatException);
  });

  test('sorts by date across months and years', () {
    final days = [Day(2027, 1, 1), Day(2026, 12, 31), Day(2026, 2, 28)]..sort();
    expect(days.map((d) => '$d'), ['2026-02-28', '2026-12-31', '2027-01-01']);
  });

  test('counts the days since another day', () {
    final day = Day(2027, 1, 2);
    expect(day.daysSince(day), 0);
    expect(day.daysSince(Day(2026, 12, 31)), 2);
    expect(Day(2026, 12, 31).daysSince(day), -2);
  });
}
