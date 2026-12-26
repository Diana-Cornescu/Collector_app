import 'package:material_ui/material_ui.dart';

/// A message in the middle of a page that has nothing else to show.
class Message extends StatelessWidget {
  const Message({super.key, required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        spacing: 8,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          Text(detail, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

/// Shows [text] at the bottom of the page for a few seconds, replacing any
/// earlier one. With [onUndo], it has an "Undo" button.
void showNotice(
  ScaffoldMessengerState messenger,
  String text, {
  VoidCallback? onUndo,
}) {
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis),
        action: onUndo == null
            ? null
            : SnackBarAction(label: 'Undo', onPressed: onUndo),
        // With a button, it would otherwise stay until dismissed.
        persist: false,
      ),
    );
}

/// Says [what] happened, with an "Undo" button that runs [undo].
void showUndo(
  ScaffoldMessengerState messenger,
  String what,
  Future<void> Function() undo,
) => showNotice(messenger, what, onUndo: () => tryToSave(messenger, undo));

/// Said when a change could not be saved.
const notSaved = 'That could not be saved. Try again.';

/// Runs [change] and says so if it fails. Returns whether it worked.
///
/// [explain] gives the message for an error that is a refusal and not a
/// failure, or null for any other error.
Future<bool> tryToSave(
  ScaffoldMessengerState messenger,
  Future<void> Function() change, {
  String? Function(Object error)? explain,
}) async {
  try {
    await change();
    return true;
  } catch (error, stack) {
    final refusal = explain?.call(error);
    if (refusal == null) debugPrint('$error\n$stack');
    if (messenger.mounted) {
      showNotice(messenger, refusal ?? notSaved);
    }
    return false;
  }
}
