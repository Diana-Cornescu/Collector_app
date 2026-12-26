import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/item.dart';
import '../domain/shortlist.dart';
import '../domain/shortlist_data_access.dart';
import 'message.dart';

/// Puts one item on the shortlist or takes it off at once. Filled in while the
/// item is on it.
class ShortlistButton extends StatefulWidget {
  const ShortlistButton({
    super.key,
    required this.item,
    required this.shortlist,
    required this.today,
  });

  final Item item;
  final ShortlistDataAccess shortlist;
  final Day Function() today;

  @override
  State<ShortlistButton> createState() => _ShortlistButtonState();
}

class _ShortlistButtonState extends State<ShortlistButton> {
  late final _type = ShortlistType.of(widget.item);
  late final _entries = widget.shortlist.watch();

  bool _isListed(List<ShortlistEntry> entries) => entries.any(
    (entry) =>
        entry.type == _type &&
        entry.item.id == widget.item.id &&
        entry.isListed(widget.today()),
  );

  Future<void> _toggle(BuildContext context, bool listed) => tryToSave(
    ScaffoldMessenger.of(context),
    () => listed
        ? widget.shortlist.remove(_type, widget.item.id)
        : widget.shortlist.add(_type, widget.item.id),
  );

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _entries,
    builder: (context, snapshot) {
      final entries = snapshot.data;
      final listed = entries != null && _isListed(entries);
      return IconButton(
        tooltip: listed ? 'Take off the shortlist' : 'Add to the shortlist',
        icon: Icon(listed ? Icons.star : Icons.star_outline),
        // Off until it is known which of the two it does.
        onPressed: entries == null ? null : () => _toggle(context, listed),
      );
    },
  );
}
