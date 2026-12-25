import 'day.dart';
import 'priority.dart';

/// What is in the capture box but not saved as a to-do yet.
class DraftCapture {
  const DraftCapture({
    this.title = '',
    this.priority = Priority.none,
    this.dueDate,
  });

  /// Exactly as typed, not cleaned up.
  final String title;
  final Priority priority;
  final Day? dueDate;

  bool get isEmpty => this == const DraftCapture();

  @override
  bool operator ==(Object other) =>
      other is DraftCapture &&
      other.title == title &&
      other.priority == priority &&
      other.dueDate == dueDate;

  @override
  int get hashCode => Object.hash(title, priority, dueDate);
}

abstract interface class DraftCaptureDataAccess {
  /// The saved draft, or an empty one.
  Future<DraftCapture> read();

  /// Replaces the saved draft.
  Future<void> save(DraftCapture draft);

  Future<void> clear();
}
