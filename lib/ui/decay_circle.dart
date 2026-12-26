import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/shortlist.dart';

/// How much of its time on the shortlist an item has left: full at the start,
/// and emptier each day. Has a sign inside if the item has less or more decay
/// than usual.
class DecayCircle extends StatelessWidget {
  const DecayCircle({super.key, required this.entry, required this.today});

  final ShortlistEntry entry;
  final Day today;

  @override
  Widget build(BuildContext context) => Semantics(
    label: [
      describeDaysLeft(entry.daysLeft(today)),
      ?describeDecay(entry.decay)?.toLowerCase(),
    ].join(', '),
    excludeSemantics: true,
    child: SizedBox.square(
      dimension: 40,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: entry.fullness(today),
            backgroundColor: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest,
          ),
          Center(child: DecaySign(entry.decay, size: 14)),
        ],
      ),
    ),
  );
}

/// A plus and an up arrow for less decay, a minus and a down arrow for more, and
/// nothing for the usual.
class DecaySign extends StatelessWidget {
  const DecaySign(this.decay, {super.key, required this.size});

  final Decay decay;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final icon in switch (decay) {
        Decay.less => const [Icons.add, Icons.arrow_upward],
        Decay.usual => const <IconData>[],
        Decay.more => const [Icons.remove, Icons.arrow_downward],
      })
        Icon(icon, size: size),
    ],
  );
}

/// "Less decay" or "More decay", or null for the usual.
String? describeDecay(Decay decay) => switch (decay) {
  Decay.less => 'Less decay',
  Decay.usual => null,
  Decay.more => 'More decay',
};

/// "1 day" or "2 days".
String describeDays(int days) => days == 1 ? '1 day' : '$days days';

/// "1 day left", "2 days left" or "No days left".
String describeDaysLeft(int days) =>
    days == 0 ? 'No days left' : '${describeDays(days)} left';
