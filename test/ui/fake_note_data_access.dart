import 'package:collector/domain/item.dart';
import 'package:collector/domain/note.dart';
import 'package:collector/domain/note_data_access.dart';

import 'fake_goal_data_access.dart';
import 'fake_item_data_access.dart';
import 'fake_project_data_access.dart';

class FakeNoteDataAccess extends FakeItemDataAccess<Note>
    implements NoteDataAccess {
  /// Notes can be linked to the given [goals] and [projects].
  FakeNoteDataAccess([super.notes = const [], this.goals, this.projects]);

  final FakeGoalDataAccess? goals;
  final FakeProjectDataAccess? projects;

  @override
  Stream<NoteList> watchGoal(String goalId) =>
      _watch((type: LinkType.goal, id: goalId));

  @override
  Stream<NoteList> watchProject(String projectId) =>
      _watch((type: LinkType.project, id: projectId));

  @override
  Stream<NoteList> watchMiscellaneous() => _watch(null);

  Stream<NoteList> _watch(NoteLink? link) => watch(() {
    final notes = all.where((n) => n.place?.link == link).toList()
      ..sort((a, b) => b.lastEditedAt.compareTo(a.lastEditedAt));
    return (
      open: notes.where((n) => !n.archived).toList(),
      archived: notes.where((n) => n.archived).toList(),
    );
  });

  @override
  Future<void> add({
    required String title,
    required String content,
    required NoteLink? link,
  }) => addNew(
    (id, time) => Note(
      id: id,
      title: cleanTitle(title),
      content: cleanContent(content),
      place: _place(link),
      archived: false,
      createdAt: time,
      lastEditedAt: time,
    ),
  );

  @override
  Future<void> edit(
    String id, {
    required String title,
    required String content,
    required NoteLink? link,
  }) async => _save(
    this[id]!,
    title: cleanTitle(title),
    content: cleanContent(content),
    place: _place(link),
    archived: this[id]!.archived,
  );

  @override
  Future<void> archive(String id) => _setArchived(id, true);

  @override
  Future<void> putBack(String id, {bool undo = false}) async {
    await _setArchived(id, false);
    putBacks.add((id: id, undo: undo));
  }

  Future<void> _setArchived(String id, bool archived) async {
    final old = this[id]!;
    _save(
      old,
      title: old.title,
      content: old.content,
      place: old.place,
      archived: archived,
    );
  }

  LinkedPlace? _place(NoteLink? link) {
    if (link == null) return null;
    final Item(:title, :archived) = switch (link.type) {
      LinkType.goal => goals![link.id]!,
      LinkType.project => projects![link.id]!,
    };
    return (link: link, title: title, archived: archived);
  }

  void _save(
    Note old, {
    required String title,
    required String content,
    required LinkedPlace? place,
    required bool archived,
  }) => save(
    Note(
      id: old.id,
      title: title,
      content: content,
      place: place,
      archived: archived,
      createdAt: old.createdAt,
      lastEditedAt: time(),
    ),
  );
}
