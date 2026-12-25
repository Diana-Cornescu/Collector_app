import 'package:material_ui/material_ui.dart';

import '../domain/item.dart';
import 'message.dart';

/// Part of a list, below a [heading] if it has one.
typedef ItemSection<T extends Item> = ({String? heading, List<T> items});

/// A live list of items, with progress, error and empty states.
class ItemList<T extends Item> extends StatelessWidget {
  const ItemList({
    super.key,
    required this.items,
    required this.failed,
    required this.empty,
    required this.row,
    this.sections,
  });

  final Stream<List<T>> items;

  /// The title shown when the list cannot be loaded.
  final String failed;

  /// Shown when there are no items.
  final Message empty;
  final Widget Function(BuildContext context, T item) row;

  /// Puts the items in order, in one or more sections. Sections with nothing in
  /// them are left out. Without this, the items are shown as they come.
  final List<ItemSection<T>> Function(List<T> items)? sections;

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
        final items => CustomScrollView(
          slivers: [
            for (final section
                in sections?.call(items) ?? [(heading: null, items: items)])
              if (section.items.isNotEmpty) ...[
                if (section.heading case final heading?)
                  SliverToBoxAdapter(child: _Heading(heading)),
                SliverList.builder(
                  itemCount: section.items.length,
                  itemBuilder: (context, index) => KeyedSubtree(
                    key: ValueKey(section.items[index].id),
                    child: row(context, section.items[index]),
                  ),
                ),
              ],
            // Keeps the last row clear of the phone's gesture bar.
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        ),
      };
    },
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Divider(height: 32),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Semantics(
          header: true,
          child: Text(text, style: Theme.of(context).textTheme.titleLarge),
        ),
      ),
    ],
  );
}
