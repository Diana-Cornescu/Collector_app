import 'package:collector/domain/note.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final time = DateTime.utc(2026, 12, 25);

  Note note({
    String id = 'n',
    String title = '',
    String content = 'Near the tap',
    LinkedPlace? place,
    bool archived = false,
    DateTime? edited,
  }) => Note(
    id: id,
    title: title,
    content: content,
    place: place,
    archived: archived,
    createdAt: time,
    lastEditedAt: edited ?? time,
  );

  group('the name', () {
    test('is the title if there is one', () {
      expect(note(title: 'Where to put it').name, 'Where to put it');
      expect(note(title: 'Seeds', content: '').name, 'Seeds');
    });

    test('is the first line that is not blank without one', () {
      for (final (content, name) in [
        ('Near the tap', 'Near the tap'),
        ('Near the tap \nNot in the shade', 'Near the tap'),
        ('Near the tap\r\nNot in the shade', 'Near the tap'),
        ('\n  \n  Near the tap\n', 'Near the tap'),
      ]) {
        expect(note(content: content).name, name, reason: content);
      }
    });
  });

  test('starts with the first two lines that are not blank', () {
    for (final (content, start) in [
      ('One', 'One'),
      ('One\nTwo\nThree', 'One\nTwo'),
      ('One\n\n  \nTwo', 'One\nTwo'),
      ('', ''),
    ]) {
      expect(note(title: 'Seeds', content: content).start, start);
    }
  });

  test('two notes are equal only when every field is', () {
    const goal = (
      link: (type: LinkType.goal, id: 'a'),
      title: 'Grow vegetables',
      archived: false,
    );
    const project = (
      link: (type: LinkType.project, id: 'a'),
      title: 'Grow vegetables',
      archived: false,
    );
    expect(note(place: goal), note(place: goal));
    expect(note(place: goal).hashCode, note(place: goal).hashCode);
    expect(note(place: goal), isNot(note(place: project)));
    for (final other in [
      note(id: 'm'),
      note(title: 'Seeds'),
      note(content: 'In the shade'),
      note(place: goal),
      note(archived: true),
      note(edited: DateTime.utc(2026, 12, 26)),
    ]) {
      expect(other, isNot(note()));
    }
  });
}
