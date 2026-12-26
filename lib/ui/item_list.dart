import 'package:material_ui/material_ui.dart';

import '../domain/item.dart';
import '../domain/snoozable_item.dart';
import 'message.dart';

/// Part of a list, below a [heading] if it has one. One that [folds] starts
/// folded up, and tapping its heading opens it.
typedef ItemSection<T extends Item> = ({
  String? heading,
  bool folds,
  List<T> items,
});

/// The active items, then the snoozed ones, in the order they are shown.
List<ItemSection<T>> snoozeSections<T extends SnoozableItem>(List<T> items) {
  final (:active, :snoozed) = snoozeOrder(items);
  return [
    (heading: null, folds: false, items: active),
    (heading: 'Snoozed', folds: false, items: snoozed),
  ];
}

/// The open items, then the archived ones folded up, in the order given.
List<ItemSection<T>> archivedSections<T extends Item>(List<T> items) => [
  (
    heading: null,
    folds: false,
    items: [
      for (final item in items)
        if (!item.archived) item,
    ],
  ),
  (
    heading: 'Archived',
    folds: true,
    items: [
      for (final item in items)
        if (item.archived) item,
    ],
  ),
];

/// A live list of items, with progress, error and empty states.
class ItemList<T extends Item> extends StatefulWidget {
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

  /// Shown when there are no items, other than in sections that fold.
  final Message empty;
  final Widget Function(BuildContext context, T item) row;

  /// Puts the items in order, in one or more sections. Sections with nothing in
  /// them are left out. Without this, the items are shown as they come.
  final List<ItemSection<T>> Function(List<T> items)? sections;

  @override
  State<ItemList<T>> createState() => _ItemListState();
}

class _ItemListState<T extends Item> extends State<ItemList<T>> {
  /// The headings of the sections that were opened.
  final _opened = <String?>{};

  void _toggle(String heading) => setState(() {
    if (!_opened.remove(heading)) _opened.add(heading);
  });

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: widget.items,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Message(title: widget.failed, detail: '${snapshot.error}');
      }
      return switch (snapshot.data) {
        null => const Center(child: CircularProgressIndicator()),
        [] => widget.empty,
        final items => _list(
          context,
          widget.sections?.call(items) ??
              [(heading: null, folds: false, items: items)],
        ),
      };
    },
  );

  Widget _list(BuildContext context, List<ItemSection<T>> sections) =>
      CustomScrollView(
        slivers: [
          if (sections.every((s) => s.folds || s.items.isEmpty))
            SliverToBoxAdapter(child: widget.empty),
          for (final (:heading, :folds, :items) in sections)
            if (items.isNotEmpty) ...[
              if (heading != null)
                SliverToBoxAdapter(
                  child: _Heading(
                    heading,
                    open: folds ? _opened.contains(heading) : null,
                    onTap: () => _toggle(heading),
                  ),
                ),
              if (!folds || _opened.contains(heading))
                SliverList.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) => KeyedSubtree(
                    key: ValueKey(items[index].id),
                    child: widget.row(context, items[index]),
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
      );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {required this.open, required this.onTap});

  final String text;

  /// Whether the section is open, or null if it does not fold.
  final bool? open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Divider(height: 32),
      Semantics(
        header: true,
        expanded: open,
        child: InkWell(
          onTap: open == null ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (open case final open?)
                  Icon(open ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
