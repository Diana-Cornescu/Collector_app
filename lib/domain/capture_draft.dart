import 'day.dart';
import 'priority.dart';

/// What is in the capture box but not saved as a to-do yet.
class CaptureDraft {
  const CaptureDraft({
    this.title = '',
    this.priority = Priority.none,
    this.dueDate,
  });

  /// Exactly as typed, not cleaned up.
  final String title;
  final Priority priority;
  final Day? dueDate;

  bool get isEmpty => this == const CaptureDraft();

  @override
  bool operator ==(Object other) =>
      other is CaptureDraft &&
      other.title == title &&
      other.priority == priority &&
      other.dueDate == dueDate;

  @override
  int get hashCode => Object.hash(title, priority, dueDate);
}
