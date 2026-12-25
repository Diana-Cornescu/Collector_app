import 'package:material_ui/material_ui.dart';

import '../domain/item.dart';
import 'message.dart';

/// A live list of items, with progress, error and empty states.
class ItemList<T extends Item> extends StatelessWidget {
  const ItemList({
    super.key,
    required this.items,
    required this.failed,
    required this.empty,
    required this.row,
  });

  final Stream<List<T>> items;

  /// The title shown when the list cannot be loaded.
  final String failed;

  /// Shown when there are no items.
  final Message empty;
  final Widget Function(BuildContext context, T item) row;

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: items,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Message(title: failed, detail: '${snapshot.error}');
      }
      return switch (snapshot.data) {
        null => const Center(child: CircularProgressIndicator()),
        [] => empty,
        final items => ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) => KeyedSubtree(
            key: ValueKey(items[index].id),
            child: row(context, items[index]),
          ),
        ),
      };
    },
  );
}
