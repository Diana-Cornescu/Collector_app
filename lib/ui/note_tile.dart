import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/note.dart';
import 'item_fields.dart';

/// One note in a list: its title if it has one, how its text starts, and the
/// day it was last edited.
class NoteTile extends StatelessWidget {
  const NoteTile({
    super.key,
    required this.note,
    required this.today,
    required this.onTap,
    this.marked = false,
  });

  final Note note;
  final Day today;
  final VoidCallback onTap;

  /// Shows an icon, to tell it apart in a list that also has other items.
  final bool marked;

  @override
  Widget build(BuildContext context) {
    final edited = describeDay(
      context,
      Day.of(note.lastEditedAt.toLocal()),
      today: today,
      inSentence: true,
    );
    final hasTitle = note.title.isNotEmpty;
    return ListTile(
      onTap: onTap,
      leading: marked
          ? const SizedBox.square(
              dimension: kMinInteractiveDimension,
              child: Icon(Icons.sticky_note_2_outlined, semanticLabel: 'Note'),
            )
          : null,
      title: _twoLines(hasTitle ? note.title : note.start),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasTitle && note.content.isNotEmpty) _twoLines(note.start),
          Text('Edited $edited'),
        ],
      ),
    );
  }

  Widget _twoLines(String text) =>
      Text(text, maxLines: 2, overflow: TextOverflow.ellipsis);
}
