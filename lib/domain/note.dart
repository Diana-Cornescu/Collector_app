import 'dart:convert';

import 'item.dart';

/// What a note can be linked to.
enum LinkType { goal, project }

/// The goal or project a note is linked to.
typedef NoteLink = ({LinkType type, String id});

/// A [NoteLink] with what is shown of that goal or project.
typedef LinkedPlace = ({NoteLink link, String title, bool archived});

/// Text that is not something to do. Its [title] is empty if it has none.
class Note extends Item {
  const Note({
    required super.id,
    required super.title,
    required this.content,
    required this.place,
    required super.archived,
    required super.createdAt,
    required super.lastEditedAt,
  });

  /// Can be empty only if there is a title.
  final String content;

  /// What the note is linked to, or null if it is miscellaneous.
  final LinkedPlace? place;

  /// The title or, without one, the first line that is not blank.
  @override
  String get name => title.isNotEmpty
      ? title
      : const LineSplitter().convert(cleanContent(content)).first.trimRight();

  @override
  Object get fields =>
      (id, title, content, place, archived, createdAt, lastEditedAt);
}

/// [text] without the spaces and blank lines at both ends. The rest is kept as
/// it is, line breaks included.
String cleanContent(String text) => text.trim();
