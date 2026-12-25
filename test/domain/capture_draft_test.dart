import 'package:collector/domain/capture_draft.dart';
import 'package:collector/domain/day.dart';
import 'package:collector/domain/priority.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starts with nothing in it', () {
    const draft = CaptureDraft();
    expect(draft.title, '');
    expect(draft.priority, Priority.none);
    expect(draft.dueDate, isNull);
    expect(draft.isEmpty, isTrue);
  });

  test('is not empty once anything is entered or chosen', () {
    expect(const CaptureDraft(title: 'b').isEmpty, isFalse);
    expect(const CaptureDraft(title: ' ').isEmpty, isFalse);
    expect(const CaptureDraft(priority: Priority.oneFlag).isEmpty, isFalse);
    expect(CaptureDraft(dueDate: Day(2026, 12, 28)).isEmpty, isFalse);
  });

  test('is equal only when every field is', () {
    CaptureDraft draft() =>
        CaptureDraft(title: 'a', dueDate: Day(2026, 12, 28));
    expect(draft(), draft());
    expect(draft().hashCode, draft().hashCode);
    expect(draft(), isNot(const CaptureDraft(title: 'a')));
  });
}
