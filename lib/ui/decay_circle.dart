import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/shortlist.dart';

/// How much of its time on the shortlist an item has left: full at the start,
/// and emptier each day, with the number of days inside.
class DecayCircle extends StatelessWidget {
  const DecayCircle({super.key, required this.entry, required this.today});

  final ShortlistEntry entry;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final daysLeft = entry.daysLeft(today);
    return Semantics(
      label: [
        describeDaysLeft(daysLeft),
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
            Padding(
              padding: const EdgeInsets.all(8),
              // Keeps the number inside when the phone's text size is large.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$daysLeft',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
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
