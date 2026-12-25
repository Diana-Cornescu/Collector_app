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
        content: Text(text, maxLines: 6, overflow: TextOverflow.ellipsis),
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
/// "to-do".
Future<bool> confirmDelete(
  BuildContext context, {
  required String type,
  required String title,
}) => confirm(
  context,
  title: 'Delete this $type?',
  text: 'This cannot be undone.\n\n$title',
  action: 'Delete',
);
