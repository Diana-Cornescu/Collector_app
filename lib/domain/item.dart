import 'priority.dart';

/// What every saved item has, whatever its type.
abstract class Item {
  const Item({
    required this.id,
    required this.title,
    required this.archived,
    required this.createdAt,
    required this.lastEditedAt,
  });

  final String id;
  final String title;
  final bool archived;

  /// In UTC, like [lastEditedAt].
  final DateTime createdAt;
  final DateTime lastEditedAt;

  /// What messages call the item.
  String get name => title;

  /// Every field as one record. Two items of the same type are equal when these
  /// are.
  Object get fields;

  @override
  bool operator ==(Object other) =>
      other is Item &&
      other.runtimeType == runtimeType &&
      other.fields == fields;

  @override
  int get hashCode => fields.hashCode;
}

/// An item that can have flags.
abstract class FlaggedItem extends Item {
  const FlaggedItem({
    required super.id,
    required super.title,
    required super.archived,
    required super.createdAt,
    required super.lastEditedAt,
    required this.priority,
  });

  final Priority priority;
}

/// Sorts more flags first, then newest first or, if not [newestFirst], oldest
/// first.
int compareFlagged(FlaggedItem a, FlaggedItem b, {bool newestFirst = true}) {
  final byPriority = b.priority.flags.compareTo(a.priority.flags);
  if (byPriority != 0) return byPriority;
  final byAge = newestFirst
      ? b.createdAt.compareTo(a.createdAt)
      : a.createdAt.compareTo(b.createdAt);
  // Keeps the order steady when two were created at the same moment.
  return byAge != 0 ? byAge : a.id.compareTo(b.id);
}

/// [items] with the latest change first.
List<T> latestFirst<T extends Item>(Iterable<T> items) =>
    [...items]..sort((a, b) {
      final byTime = b.lastEditedAt.compareTo(a.lastEditedAt);
      // Keeps the order steady when two were changed at the same moment.
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });

/// The changes that work the same for every type of item. Each also updates the
/// item's edit time.
///
/// Changing an item that no longer exists throws a [StateError].
abstract interface class ItemDataAccess {
  Future<void> archive(String id);

  /// Takes an item out of the archive. It does not return to the shortlist,
  /// unless this is an [undo] of what archived it.
  Future<void> putBack(String id, {bool undo = false});

  /// Removes an item for good. Does nothing if it is already gone.
  Future<void> delete(String id);
}

final _lineBreaks = RegExp(r'[\r\n]+');

/// [text] as a one-line title: line breaks become spaces, and spaces at both
/// ends are removed. An empty result must not be saved.
String cleanTitle(String text) => text.trim().replaceAll(_lineBreaks, ' ');
