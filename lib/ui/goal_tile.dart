import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/goal.dart';
import 'item_fields.dart';

/// One goal in a list: title, number of open strategies, whether a check-in is
/// due, and whether it is pinned.
class GoalTile extends StatelessWidget {
  const GoalTile({
    super.key,
    required this.goal,
    required this.today,
    required this.onTap,
  });

  final Goal goal;
  final Day today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    title: Text(goal.title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: Text(
      describeOpen(goal.openStrategies, one: 'strategy', many: 'strategies'),
    ),
    trailing: rowEnd(
      goal.isCheckInDue(today)
          ? Text(
              'Check-in due',
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            )
          : null,
      pinned: goal.pinned,
    ),
  );
}
