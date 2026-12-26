import 'package:material_ui/material_ui.dart';

/// Puts an item on hold, on its edit page.
class SnoozeSwitch extends StatelessWidget {
  const SnoozeSwitch({
    super.key,
    required this.type,
    required this.snooze,
    required this.onChanged,
  });

  /// What the item is, such as "goal".
  final String type;
  final bool snooze;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: const Text('Snooze'),
    subtitle: Text('Put this $type on hold'),
    value: snooze,
    onChanged: onChanged,
  );
}
