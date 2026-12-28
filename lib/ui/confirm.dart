import 'package:material_ui/material_ui.dart';

/// Asks before something that cannot be undone. Returns true only when the
/// [action] button is pressed.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final colors = Theme.of(context).colorScheme;
      return AlertDialog(
        title: Text(title),
        content: Text(text, maxLines: 12, overflow: TextOverflow.ellipsis),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// Asks before deleting the item called [title]. [type] is what it is, such as
/// "to-do". [warning] says what else is deleted with it.
Future<bool> confirmDelete(
  BuildContext context, {
  required String type,
  required String title,
  String? warning,
}) => confirm(
  context,
  title: 'Delete this $type?',
  text: '${warning == null ? '' : '$warning '}This cannot be undone.\n\n$title',
  action: 'Delete',
);

/// Says that the [count] notes linked to something stay when it is deleted, or
/// null if there are none.
String? notesStayNotice(int count) => switch (count) {
  0 => null,
  1 => 'Its note stays, in Miscellaneous notes.',
  _ => 'Its $count notes stay, in Miscellaneous notes.',
};

/// [sentences] as one text, or null if there are none.
String? joinSentences(List<String?> sentences) {
  final text = sentences.nonNulls.join(' ');
  return text.isEmpty ? null : text;
}

/// Says how many children are deleted together with their parent, or null if it
/// has none. A child is called [one], and several are called [many].
String? childrenDeleteWarning({
  required int open,
  required int archived,
  required String one,
  required String many,
}) {
  final count = open + archived;
  if (count == 0) return null;
  final children = count == 1 ? one : many;
  if (open == 0) return 'This also deletes its $count archived $children.';
  final included = archived == 0 ? '' : ', archived ones included';
  return 'This also deletes its $count $children$included.';
}
