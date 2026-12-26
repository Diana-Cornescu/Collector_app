import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/shortlist.dart';
import '../domain/shortlist_data_access.dart';
import 'decay_circle.dart';
import 'message.dart';
import 'number_stepper.dart';

/// The circle of an item on the shortlist. Tapping it opens a small window to
/// change how long the item stays there.
class DecayButton extends StatelessWidget {
  const DecayButton({
    super.key,
    required this.entry,
    required this.shortlist,
    required this.today,
  });

  final ShortlistEntry entry;
  final ShortlistDataAccess shortlist;
  final Day Function() today;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Change decay',
    padding: const EdgeInsets.all(4),
    icon: DecayCircle(entry: entry, today: today()),
    onPressed: () => showDialog<void>(
      context: context,
      builder: (_) =>
          _DecayWindow(entry: entry, shortlist: shortlist, today: today),
    ),
  );
}

class _DecayWindow extends StatefulWidget {
  const _DecayWindow({
    required this.entry,
    required this.shortlist,
    required this.today,
  });

  /// The entry as it was when the window was opened.
  final ShortlistEntry entry;
  final ShortlistDataAccess shortlist;
  final Day Function() today;

  @override
  State<_DecayWindow> createState() => _DecayWindowState();
}

class _DecayWindowState extends State<_DecayWindow> {
  // Keeps the last details once the item has left, while the window closes. An
  // item whose days ran out is still here, so they can be raised again.
  late final _entry = widget.shortlist.watch().expand(
    (entries) => entries.where((entry) => entry.isOf(widget.entry.item)),
  );
  var _failed = false;

  /// Runs [change]. Messages at the bottom of the page would be behind this
  /// window, so it says itself if that fails. Returns whether it worked.
  Future<bool> _save(
    Future<void> Function(ShortlistType type, String id) change,
  ) async {
    var worked = false;
    try {
      await change(widget.entry.type, widget.entry.item.id);
      worked = true;
    } catch (error, stack) {
      debugPrint('$error\n$stack');
    }
    if (mounted) setState(() => _failed = !worked);
    return worked;
  }

  void _setDays(int? days) =>
      _save((type, id) => widget.shortlist.setOwnDays(type, id, days));

  Future<void> _takeOff() async {
    if (await _save(widget.shortlist.remove) && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _entry,
    initialData: widget.entry,
    builder: (context, snapshot) =>
        _window(context, snapshot.data ?? widget.entry),
  );

  Widget _window(BuildContext context, ShortlistEntry entry) {
    final theme = Theme.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(
        entry.item.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            describeDaysLeft(entry.daysLeft(widget.today())),
            style: theme.textTheme.titleMedium,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Days'),
            subtitle: Text(
              entry.ownDays == null
                  ? 'The default'
                  : 'The default is ${entry.defaultDays}',
            ),
            trailing: NumberStepper(
              value: entry.days,
              lower: 'Fewer days',
              raise: 'More days',
              isValid: isValidDecayDays,
              onChanged: _setDays,
            ),
          ),
          TextButton(
            onPressed: entry.ownDays == null ? null : () => _setDays(null),
            child: const Text('Use the default'),
          ),
          TextButton(
            onPressed: entry.wasReset
                ? null
                : () => _save(widget.shortlist.resetDecay),
            child: Text(entry.wasReset ? 'Decay was reset' : 'Reset decay'),
          ),
          TextButton(
            onPressed: _takeOff,
            child: const Text('Take off the shortlist'),
          ),
          if (_failed)
            Text(notSaved, style: TextStyle(color: theme.colorScheme.error)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
