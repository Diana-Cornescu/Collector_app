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
}

/// The changes that work the same for every type of item. Each also updates the
/// item's edit time.
///
/// Changing an item that no longer exists throws a [StateError].
abstract interface class ItemDataAccess {
  Future<void> archive(String id);

  /// Takes an item out of the archive.
  Future<void> putBack(String id);

  /// Removes an item for good. Does nothing if it is already gone.
  Future<void> delete(String id);
}

final _lineBreaks = RegExp(r'[\r\n]+');

/// [text] as a one-line title: line breaks become spaces, and spaces at both
/// ends are removed. An empty result must not be saved.
String cleanTitle(String text) => text.trim().replaceAll(_lineBreaks, ' ');
