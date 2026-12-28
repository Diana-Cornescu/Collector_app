import 'package:collector/data/app_database.dart';
import 'package:collector/data/drift_goal_data_access.dart';
import 'package:collector/data/drift_note_data_access.dart';
import 'package:collector/data/drift_project_data_access.dart';
import 'package:collector/domain/note.dart';
import 'package:collector/domain/note_data_access.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Goals and projects are tested here too, as far as they and notes affect each
// other.
void main() {
  late AppDatabase db;
  late DriftGoalDataAccess goals;
  late DriftProjectDataAccess projects;
  late DriftNoteDataAccess notes;
  late DateTime now;
  late int nextId;

  setUp(() {
    now = DateTime.utc(2026, 12, 25, 10);
    nextId = 1;
    db = AppDatabase(NativeDatabase.memory());
    DateTime clock() => now;
    String newId() => '${nextId++}';
    goals = DriftGoalDataAccess(db, now: clock, newId: newId);
    projects = DriftProjectDataAccess(db, now: clock, newId: newId);
    notes = DriftNoteDataAccess(db, now: clock, newId: newId);
  });
  tearDown(() => db.close());

  void wait() => now = now.add(const Duration(minutes: 1));

  Future<NoteLink> addGoal([String title = 'Grow vegetables']) async {
    final link = (type: LinkType.goal, id: '$nextId');
    await goals.add(title);
    return link;
  }

  Future<NoteLink> addProject([String title = 'Build a garden bed']) async {
    final link = (type: LinkType.project, id: '$nextId');
    await projects.add(title);
    return link;
  }

  Future<String> addNote(
    String content, {
    String title = '',
    NoteLink? link,
  }) async {
    final id = '$nextId';
    await notes.add(title: title, content: content, link: link);
    return id;
  }

  Stream<NoteList> watch(NoteLink? link) => switch (link) {
    null => notes.watchMiscellaneous(),
    (type: LinkType.goal, :final id) => notes.watchGoal(id),
    (type: LinkType.project, :final id) => notes.watchProject(id),
  };

  Future<NoteList> of(NoteLink? link) => watch(link).first;

  List<String> texts(List<Note> list) => [for (final n in list) n.content];

  group('adding', () {
    test('saves an open note without a link', () async {
      await addNote('Near the tap', title: 'Where to put it');
      final (:open, :archived) = await of(null);
      expect(open, [
        Note(
          id: '1',
          title: 'Where to put it',
          content: 'Near the tap',
          place: null,
          archived: false,
          createdAt: now,
          lastEditedAt: now,
        ),
      ]);
      expect(archived, isEmpty);
    });

    test('links to a goal or a project, and loads its title', () async {
      final goal = await addGoal();
      final project = await addProject();
      await addNote('For the goal', link: goal);
      await addNote('For the project', link: project);
      expect((await of(goal)).open.single.place, (
        link: goal,
        title: 'Grow vegetables',
        archived: false,
      ));
      expect((await of(project)).open.single.place, (
        link: project,
        title: 'Build a garden bed',
        archived: false,
      ));
    });

    test('cleans up both ends of the text and keeps the rest', () async {
      await addNote('\n \n  Near the tap.\n\n  Not in  the shade. \n\n');
      expect(texts((await of(null)).open), [
        'Near the tap.\n\n  Not in  the shade.',
      ]);
    });

    test('cleans up the title, and a blank one counts as none', () async {
      await addNote('One', title: '  Where\nto put it ');
      await addNote('Two', title: ' \n ');
      final open = (await of(null)).open;
      expect(
        {for (final n in open) n.content: n.title},
        {'One': 'Where to put it', 'Two': ''},
      );
      final rows = await db.select(db.notes).get();
      expect({for (final row in rows) row.title}, {'Where to put it', null});
    });

    test('accepts a title only, but not a note with neither', () async {
      await addNote(' \n ', title: 'Where to put it');
      expect(texts((await of(null)).open), ['']);
      await expectLater(addNote(' \n ', title: '  '), throwsArgumentError);
      expect((await of(null)).open, hasLength(1));
    });

    test('keeps very long text whole', () async {
      final long = 'line\n' * 20000;
      await addNote(long);
      expect(texts((await of(null)).open), [long.trim()]);
    });

    test('is refused when the goal or project does not exist', () async {
      for (final type in LinkType.values) {
        await expectLater(
          addNote('Lost', link: (type: type, id: 'missing')),
          throwsA(isA<SqliteException>()),
        );
      }
      expect(await db.select(db.notes).get(), isEmpty);
    });
  });

  group('lists', () {
    test('hold only their own notes', () async {
      final links = [
        await addGoal('Goal 1'),
        await addGoal('Goal 2'),
        await addProject('Project 1'),
        await addProject('Project 2'),
        null,
      ];
      for (final link in links) {
        await addNote('$link', link: link);
      }
      for (final link in links) {
        expect(texts((await of(link)).open), ['$link']);
      }
    });

    test('put the last edited first, and split off the archived', () async {
      final a = await addNote('a');
      wait();
      final b = await addNote('b');
      wait();
      final c = await addNote('c');
      wait();
      await addNote('d');
      wait();
      await notes.edit(a, title: '', content: 'a2', link: null);
      expect(texts((await of(null)).open), ['a2', 'd', 'c', 'b']);
      wait();
      await notes.archive(c);
      wait();
      await notes.archive(b);
      final (:open, :archived) = await of(null);
      expect(texts(open), ['a2', 'd']);
      expect(texts(archived), ['b', 'c']);
    });

    test('keep a steady order for the same moment', () async {
      for (final content in ['1', '2', '3']) {
        await addNote(content);
      }
      expect(texts((await of(null)).open), ['1', '2', '3']);
    });

    test('follow every change', () async {
      final goal = await addGoal();
      final seen = <List<String>>[];
      final listening = notes.watchMiscellaneous().listen(
        (list) => seen.add(texts(list.open)),
      );
      addTearDown(listening.cancel);
      await pumpEventQueue();
      final id = await addNote('For later');
      await pumpEventQueue();
      await notes.edit(id, title: '', content: 'For the goal', link: goal);
      await pumpEventQueue();
      await goals.delete(goal.id);
      await pumpEventQueue();
      expect(seen, [
        <String>[],
        ['For later'],
        <String>[],
        ['For the goal'],
      ]);
    });
  });

  group('editing', () {
    test('changes the title, text and link, and the edit time', () async {
      final project = await addProject();
      final created = now;
      final id = await addNote('Near the tap');
      wait();
      await notes.edit(
        id,
        title: ' Where to\nput it ',
        content: ' Not in the shade\n',
        link: project,
      );
      expect((await of(null)).open, isEmpty);
      expect((await of(project)).open, [
        Note(
          id: id,
          title: 'Where to put it',
          content: 'Not in the shade',
          place: (link: project, title: 'Build a garden bed', archived: false),
          archived: false,
          createdAt: created,
          lastEditedAt: now,
        ),
      ]);
    });

    test('moves a note between a goal, a project and neither', () async {
      final goal = await addGoal();
      final project = await addProject();
      final id = await addNote('Moving');
      for (final link in [goal, project, goal, null]) {
        await notes.edit(id, title: '', content: 'Moving', link: link);
        for (final place in [goal, project, null]) {
          expect(
            (await of(place)).open,
            hasLength(place == link ? 1 : 0),
            reason: 'moved to $link, looking in $place',
          );
        }
      }
    });

    test('can remove the title or the text, but not both', () async {
      final id = await addNote('Near the tap', title: 'Tap');
      await notes.edit(id, title: ' ', content: 'Near the tap', link: null);
      expect((await of(null)).open.single.title, '');
      await notes.edit(id, title: 'Tap', content: ' ', link: null);
      final before = (await of(null)).open;
      expect(before.single.content, '');
      wait();
      await expectLater(
        notes.edit(id, title: ' ', content: '\n', link: null),
        throwsArgumentError,
      );
      expect((await of(null)).open, before);
    });

    test('changes nothing when the new link does not exist', () async {
      final goal = await addGoal();
      final id = await addNote('Near the tap', link: goal);
      final before = await of(goal);
      wait();
      await expectLater(
        notes.edit(
          id,
          title: 'New',
          content: 'New',
          link: (type: LinkType.project, id: 'missing'),
        ),
        throwsA(isA<SqliteException>()),
      );
      expect((await of(goal)).open, before.open);
    });

    test('works on an archived note, which stays archived', () async {
      final id = await addNote('Old');
      await notes.archive(id);
      await notes.edit(id, title: '', content: 'New', link: null);
      expect(texts((await of(null)).archived), ['New']);
    });
  });

  group('archiving, putting back and deleting', () {
    test('keep the link', () async {
      final goal = await addGoal();
      final id = await addNote('Near the tap', link: goal);
      await notes.archive(id);
      expect((await of(goal)).open, isEmpty);
      expect((await of(goal)).archived.single.place!.link, goal);
      await notes.putBack(id);
      expect((await of(goal)).open.single.place!.link, goal);
      expect((await of(goal)).archived, isEmpty);
    });

    test('deleting removes only that note', () async {
      final id = await addNote('a');
      await addNote('b');
      await notes.delete(id);
      expect(texts((await of(null)).open), ['b']);
    });

    test('something that no longer exists', () async {
      final id = await addNote('a');
      await notes.delete(id);
      await notes.delete(id);
      await expectLater(notes.archive(id), throwsStateError);
      await expectLater(notes.putBack(id), throwsStateError);
      await expectLater(
        notes.edit(id, title: '', content: 'b', link: null),
        throwsStateError,
      );
      expect(await db.select(db.notes).get(), isEmpty);
    });
  });

  // The same for both, so each is checked with its own way to change it.
  for (final type in LinkType.values) {
    group('a ${type.name} with notes', () {
      late NoteLink link;
      setUp(
        () async => link = switch (type) {
          LinkType.goal => await addGoal(),
          LinkType.project => await addProject(),
        },
      );

      Future<int> count(String id) async => switch (type) {
        LinkType.goal => (await goals.watchOne(id).first)!.linkedNotes,
        LinkType.project => (await projects.watchOne(id).first)!.linkedNotes,
      };

      final items = {
        LinkType.goal: () => goals,
        LinkType.project: () => projects,
      }[type]!;

      test('counts them, archived ones included', () async {
        final other = switch (type) {
          LinkType.goal => await addProject(),
          LinkType.project => await addGoal(),
        };
        expect(await count(link.id), 0);
        await addNote('a', link: link);
        await notes.archive(await addNote('b', link: link));
        await addNote('c', link: other);
        await addNote('d');
        expect(await count(link.id), 2);
      });

      test('keeps them when it is archived and put back', () async {
        await addNote('a', link: link);
        final before = (await of(link)).open.single;
        wait();
        await items().archive(link.id);
        final during = (await of(link)).open.single;
        expect(during.place!.archived, isTrue);
        expect(during.lastEditedAt, before.lastEditedAt);
        expect((await of(null)).open, isEmpty);
        await items().putBack(link.id);
        expect((await of(link)).open.single, before);
      });

      test('leaves them without a link when it is deleted', () async {
        await addNote('a', link: link);
        await notes.archive(await addNote('b', link: link));
        final edited = now;
        wait();
        await items().delete(link.id);
        final (:open, :archived) = await of(null);
        expect(texts(open), ['a']);
        expect(texts(archived), ['b']);
        for (final note in [...open, ...archived]) {
          expect(note.place, isNull);
          expect(note.lastEditedAt, edited);
        }
      });
    });
  }
}
