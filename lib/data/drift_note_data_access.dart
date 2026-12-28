import 'package:drift/drift.dart';

import '../domain/item.dart';
import '../domain/note.dart';
import '../domain/note_data_access.dart';
import 'app_database.dart';
import 'drift_item_data_access.dart';
import 'tables.dart';

class DriftNoteDataAccess extends DriftItemDataAccess<Notes, NoteRow, Note>
    implements NoteDataAccess {
  DriftNoteDataAccess(AppDatabase db, {super.now, super.newId})
    : super(db, db.notes);

  late final _goalTitle = _ofGoal(db.goals.title);
  late final _goalArchived = _ofGoal(db.goals.archived);
  late final _projectTitle = _ofProject(db.projects.title);
  late final _projectArchived = _ofProject(db.projects.archived);

  Expression<V> _ofGoal<V extends Object>(Expression<V> value) =>
      related(db.goals, value, db.goals.id.equalsExp(db.notes.goalId));

  Expression<V> _ofProject<V extends Object>(Expression<V> value) =>
      related(db.projects, value, db.projects.id.equalsExp(db.notes.projectId));

  @override
  List<Expression> get extraColumns => [
    _goalTitle,
    _goalArchived,
    _projectTitle,
    _projectArchived,
  ];

  Stream<NoteList> _watchPlace(Expression<bool> Function(Notes) where) =>
      watchChildren(where, (notes) => [...notes]);

  @override
  Stream<NoteList> watchGoal(String goalId) =>
      _watchPlace((n) => n.goalId.equals(goalId));

  @override
  Stream<NoteList> watchProject(String projectId) =>
      _watchPlace((n) => n.projectId.equals(projectId));

  @override
  Stream<NoteList> watchMiscellaneous() =>
      _watchPlace((n) => n.goalId.isNull() & n.projectId.isNull());

  @override
  Future<void> add({
    required String title,
    required String content,
    required NoteLink? link,
  }) async {
    final fields = _fields(title, content, link);
    await insert(
      (id, time) => fields.copyWith(
        id: Value(id),
        createdAt: Value(time),
        lastEditedAt: Value(time),
      ),
    );
  }

  @override
  Future<void> edit(
    String id, {
    required String title,
    required String content,
    required NoteLink? link,
  }) async => change(id, _fields(title, content, link));

  NotesCompanion _fields(String title, String content, NoteLink? link) {
    final cleanedTitle = cleanTitle(title);
    final cleanedContent = cleanContent(content);
    if (cleanedTitle.isEmpty && cleanedContent.isEmpty) {
      throw ArgumentError('A note needs a title or some text');
    }
    String? idOf(LinkType type) => link?.type == type ? link!.id : null;
    return NotesCompanion(
      title: Value(cleanedTitle.isEmpty ? null : cleanedTitle),
      content: Value(cleanedContent),
      goalId: Value(idOf(LinkType.goal)),
      projectId: Value(idOf(LinkType.project)),
    );
  }

  @override
  Note toItem(TypedResult result) {
    final row = result.readTable(table);
    return Note(
      id: row.id,
      title: row.title ?? '',
      content: row.content,
      place: switch (row) {
        NoteRow(:final goalId?) => (
          link: (type: LinkType.goal, id: goalId),
          title: result.read(_goalTitle)!,
          archived: result.read(_goalArchived)!,
        ),
        NoteRow(:final projectId?) => (
          link: (type: LinkType.project, id: projectId),
          title: result.read(_projectTitle)!,
          archived: result.read(_projectArchived)!,
        ),
        _ => null,
      },
      archived: row.archived,
      createdAt: row.createdAt,
      lastEditedAt: row.lastEditedAt,
    );
  }
}
