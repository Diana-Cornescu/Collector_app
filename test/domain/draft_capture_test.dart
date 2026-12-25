import 'package:collector/domain/draft_capture.dart';
import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starts with nothing in it', () {
    const draft = DraftCapture();
    expect(draft.title, '');
    expect(draft.priority, Priority.none);
    expect(draft.dueDate, isNull);
    expect(draft.isEmpty, isTrue);
  });

  test('is not empty once anything is entered or chosen', () {
    expect(const DraftCapture(title: 'b').isEmpty, isFalse);
    expect(const DraftCapture(title: ' ').isEmpty, isFalse);
    expect(const DraftCapture(priority: Priority.oneFlag).isEmpty, isFalse);
    expect(DraftCapture(dueDate: Day(2026, 12, 28)).isEmpty, isFalse);
  });

  test('is equal only when every field is', () {
    DraftCapture draft() =>
        DraftCapture(title: 'a', dueDate: Day(2026, 12, 28));
    expect(draft(), draft());
    expect(draft().hashCode, draft().hashCode);
    expect(draft(), isNot(const DraftCapture(title: 'a')));
  });
}
