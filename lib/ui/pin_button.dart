import 'package:material_ui/material_ui.dart';

import '../domain/pin_limit.dart';
import '../domain/pinnable_item.dart';
import 'message.dart';

/// Pins or unpins one item at once. Filled in while the item is pinned.
class PinButton extends StatelessWidget {
  const PinButton({
    super.key,
    required this.type,
    required this.id,
    required this.pinned,
    required this.items,
    this.messengerKey,
    this.onChanged,
  });

  /// What the item is, such as "to-do".
  final String type;
  final String id;
  final bool pinned;
  final PinnableDataAccess items;

  /// Where to show messages, if not in the closest messenger.
  final GlobalKey<ScaffoldMessengerState>? messengerKey;

  /// Called with the new state once it is saved.
  final ValueChanged<bool>? onChanged;

  Future<void> _toggle(BuildContext context) async {
    final saved = await tryToSave(
      messengerKey?.currentState ?? ScaffoldMessenger.of(context),
      () => pinned ? items.unpin(id) : items.pin(id),
      explain: (error) =>
          error is PinLimitReached ? _describeLimit(error.limit) : null,
    );
    if (saved && context.mounted) onChanged?.call(!pinned);
  }

  String _describeLimit(int limit) {
    final what = limit == 1 ? type : '${type}s';
    final advice = limit < highestMaxPins
        ? 'Unpin one, or raise the limit in Settings.'
        : 'Unpin one first.';
    return 'You can pin up to $limit $what. $advice';
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: pinned ? 'Unpin' : 'Pin',
    icon: Icon(pinned ? Icons.push_pin : Icons.push_pin_outlined),
    onPressed: () => _toggle(context),
  );
}
