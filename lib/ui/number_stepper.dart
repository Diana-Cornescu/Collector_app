import 'package:material_ui/material_ui.dart';

/// A number with a minus and a plus button.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.value,
    required this.lower,
    required this.raise,
    required this.isValid,
    required this.onChanged,
  });

  final int value;

  /// What the minus button does, such as "Fewer days".
  final String lower;

  /// What the plus button does.
  final String raise;

  /// Whether a number can be chosen. A button is off when its number cannot.
  final bool Function(int value) isValid;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _button(lower, Icons.remove, value - 1),
      Text('$value', style: Theme.of(context).textTheme.titleMedium),
      _button(raise, Icons.add, value + 1),
    ],
  );

  Widget _button(String tooltip, IconData icon, int next) => IconButton(
    tooltip: tooltip,
    icon: Icon(icon),
    onPressed: isValid(next) ? () => onChanged(next) : null,
  );
}
