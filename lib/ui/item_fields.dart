import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/priority.dart';
import 'pick_day.dart';

/// Goes from no flags to one, to two, and back to none.
class FlagButton extends StatelessWidget {
  const FlagButton({
    super.key,
    required this.priority,
    required this.onChanged,
  });

  final Priority priority;
  final ValueChanged<Priority> onChanged;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: switch (priority) {
      Priority.none => 'No flags',
      Priority.oneFlag => 'One flag',
      Priority.twoFlags => 'Two flags',
    },
    icon: priority == Priority.none
        ? const Icon(Icons.outlined_flag)
        : Flags(priority),
    onPressed: () => onChanged(
      Priority.values[(priority.index + 1) % Priority.values.length],
    ),
  );
}

/// Opens the date picker. [label] says what the date is for.
class DayButton extends StatelessWidget {
  const DayButton({
    super.key,
    required this.label,
    required this.day,
    required this.today,
    this.allowFuture = true,
    required this.onChanged,
  });

  final String label;
  final Day? day;
  final Day Function() today;

  /// Whether days after today can be picked.
  final bool allowFuture;
  final ValueChanged<Day?> onChanged;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    icon: const Icon(Icons.event),
    onPressed: () async {
      final picked = await pickDay(
        context,
        selected: day,
        today: today(),
        allowFuture: allowFuture,
      );
      if (picked != null && context.mounted) onChanged(picked);
    },
  );
}

/// The chosen date, with a button to remove it.
class DayChip extends StatelessWidget {
  const DayChip({
    super.key,
    required this.label,
    required this.day,
    required this.today,
    required this.onRemoved,
  });

  /// What the date is for, as in [DayButton].
  final String label;
  final Day day;
  final Day today;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) => InputChip(
    label: Text(describeDay(context, day, today: today)),
    deleteButtonTooltipMessage: 'Remove ${label.toLowerCase()}',
    onDeleted: onRemoved,
  );
}

/// The date button and the chosen date.
class DayField extends StatelessWidget {
  const DayField({
    super.key,
    required this.label,
    required this.day,
    required this.today,
    this.allowFuture = true,
    required this.onChanged,
  });

  /// What the date is for, such as "Due date".
  final String label;
  final Day? day;
  final Day Function() today;

  /// As in [DayButton].
  final bool allowFuture;
  final ValueChanged<Day?> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      DayButton(
        label: label,
        day: day,
        today: today,
        allowFuture: allowFuture,
        onChanged: onChanged,
      ),
      if (day case final day?)
        DayChip(
          label: label,
          day: day,
          today: today(),
          onRemoved: () => onChanged(null),
        ),
    ],
  );
}

/// The flag button and the date, for an edit page.
class FlagAndDayFields extends StatelessWidget {
  const FlagAndDayFields({
    super.key,
    required this.priority,
    required this.onPriorityChanged,
    required this.dayLabel,
    required this.day,
    required this.onDayChanged,
    required this.today,
  });

  final Priority priority;
  final ValueChanged<Priority> onPriorityChanged;

  /// What the date is for, such as "Due date".
  final String dayLabel;
  final Day? day;
  final ValueChanged<Day?> onDayChanged;
  final Day Function() today;

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      FlagButton(priority: priority, onChanged: onPriorityChanged),
      DayField(
        label: dayLabel,
        day: day,
        today: today,
        onChanged: onDayChanged,
      ),
    ],
  );
}

/// A small title above [child], on an edit page.
class Titled extends StatelessWidget {
  const Titled({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleSmall),
      child,
    ],
  );
}

/// One or two flags side by side.
class Flags extends StatelessWidget {
  const Flags(this.priority, {super.key});

  final Priority priority;

  @override
  Widget build(BuildContext context) => Semantics(
    label: priority == Priority.oneFlag ? 'One flag' : 'Two flags',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < priority.flags; i++) const Icon(Icons.flag),
      ],
    ),
  );
}

/// The end of a row: [trailing] if there is any, then a pin icon if the item is
/// [pinned], then [last] if there is any.
Widget? rowEnd(Widget? trailing, {bool pinned = false, Widget? last}) =>
    pinned || last != null
    ? Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          ?trailing,
          if (pinned)
            const Icon(Icons.push_pin, size: 20, semanticLabel: 'Pinned'),
          ?last,
        ],
      )
    : trailing;

/// What [kind] of item a row is about, in a list with several types, and a
/// [detail] such as its date. On two lines if they do not fit on one.
class KindLine extends StatelessWidget {
  const KindLine({super.key, required this.kind, this.detail});

  /// Such as "To-do" or "Subtask of Paint the fence".
  final String kind;
  final Widget? detail;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 4,
    children: [
      Text(
        detail == null ? kind : '$kind,',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      ?detail,
    ],
  );
}

/// How many children are open, such as "3 subtasks". A child is called [one], and
/// several are called [many].
String describeOpen(int count, {required String one, required String many}) =>
    switch (count) {
      0 => 'No open $many',
      1 => '1 $one',
      _ => '$count $many',
    };

/// [day] in a short form: "Today", "Tomorrow", "Mon, Dec 28", or "Jan 3, 2027"
/// in another year. "Today" and "Tomorrow" have no capital if [inSentence].
String describeDay(
  BuildContext context,
  Day day, {
  required Day today,
  bool inSentence = false,
}) {
  if (day == today) return inSentence ? 'today' : 'Today';
  if (day == Day.of(DateTime.utc(today.year, today.month, today.day + 1))) {
    return inSentence ? 'tomorrow' : 'Tomorrow';
  }
  final date = DateTime(day.year, day.month, day.day);
  final format = MaterialLocalizations.of(context);
  return day.year == today.year
      ? format.formatMediumDate(date)
      : format.formatShortDate(date);
}
