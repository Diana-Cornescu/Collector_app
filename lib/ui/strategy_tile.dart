import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import '../domain/strategy.dart';
import 'item_fields.dart';

/// One strategy in a list: title, status, outcome, check-in date and flags.
class StrategyTile extends StatelessWidget {
  const StrategyTile({
    super.key,
    required this.strategy,
    required this.today,
    required this.onTap,
  });

  final Strategy strategy;
  final Day today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    title: Text(strategy.title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: Text.rich(
      TextSpan(
        text: [
          strategy.status.label,
          ?strategy.outcome?.label,
          if (strategy.checkInDate != null) '',
        ].join(' · '),
        children: [
          if (strategy.checkInDate case final date?)
            TextSpan(
              text: 'Check-in: ${describeDay(context, date, today: today)}',
              style: strategy.isCheckInDue(today)
                  ? TextStyle(color: Theme.of(context).colorScheme.primary)
                  : null,
            ),
        ],
      ),
    ),
    trailing: strategy.priority == Priority.none
        ? null
        : Flags(strategy.priority),
  );
}

extension StatusLabel on StrategyStatus {
  String get label => switch (this) {
    StrategyStatus.notTried => 'Not tried',
    StrategyStatus.trying => 'Trying',
    StrategyStatus.closed => 'Closed',
  };
}

extension OutcomeLabel on StrategyOutcome {
  String get label => switch (this) {
    StrategyOutcome.worked => 'Worked',
    StrategyOutcome.didNotWork => "Didn't work",
    StrategyOutcome.mixed => 'Mixed',
  };
}
