import 'item.dart';
import 'note.dart';

/// The notes of one place: the open and the archived ones, each with the latest
/// change first.
typedef NoteList = ({List<Note> open, List<Note> archived});

/// Saves and loads notes. Each list is emitted again after every change.
abstract interface class NoteDataAccess implements ItemDataAccess {
  Stream<NoteList> watchGoal(String goalId);

  Stream<NoteList> watchProject(String projectId);

  /// The notes that are not linked to anything.
  Stream<NoteList> watchMiscellaneous();

  /// Throws an [ArgumentError] if both the title and the content are blank.
  Future<void> add({
    required String title,
    required String content,
    required NoteLink? link,
  });

  /// Throws an [ArgumentError] if both the title and the content are blank.
  Future<void> edit(
    String id, {
    required String title,
    required String content,
    required NoteLink? link,
  });
}
