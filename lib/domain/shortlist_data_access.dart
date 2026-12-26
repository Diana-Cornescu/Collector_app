import 'shortlist.dart';

/// Saves and loads the shortlist. Items themselves are never changed here.
abstract interface class ShortlistDataAccess {
  /// Everything put on the shortlist, in no order. Leaves out items that are
  /// archived and routines done since they were added, but not items with no
  /// days left, because that depends on the day: use [shortlistOrder]. Emits
  /// again after every change, also to the items and the setting.
  Stream<List<ShortlistEntry>> watch();

  /// Puts an item on the shortlist with its full days. Does nothing if it is
  /// there already. Throws a [StateError] if the item is archived or gone.
  Future<void> add(ShortlistType type, String id);

  /// Does nothing if the item is not on the shortlist.
  Future<void> remove(ShortlistType type, String id);

  /// Gives an item its full days again. Throws a [StateError] if that was done
  /// before, or if the item is not on the shortlist.
  Future<void> resetDecay(ShortlistType type, String id);

  /// Gives an item its own number of [days], or null to follow the setting.
  /// Throws a [RangeError] if the user cannot choose this number, and a
  /// [StateError] if the item is not on the shortlist.
  Future<void> setOwnDays(ShortlistType type, String id, int? days);

  /// Forgets items that have no days left, so raising the setting later does
  /// not bring them back.
  Future<void> cleanUp();
}
