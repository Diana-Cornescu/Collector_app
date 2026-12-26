import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/shortlist.dart';

/// How much of its time on the shortlist an item has left: full at the start,
/// and emptier each day.
class DecayCircle extends StatelessWidget {
  const DecayCircle({super.key, required this.entry, required this.today});

  final ShortlistEntry entry;
  final Day today;

  @override
  Widget build(BuildContext context) => Semantics(
    label: describeDaysLeft(entry.daysLeft(today)),
    excludeSemantics: true,
    child: SizedBox.square(
      dimension: 36,
      child: CircularProgressIndicator(
        value: entry.fullness(today),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
    ),
  );
}

/// "1 day left" or "2 days left".
String describeDaysLeft(int days) =>
    days == 1 ? '1 day left' : '$days days left';
