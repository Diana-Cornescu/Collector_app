import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/item.dart';
import '../domain/priority.dart';
import '../domain/routine.dart';
import '../domain/routine_data_access.dart';
import '../domain/settings_data_access.dart';
import '../domain/shortlist.dart';
import '../domain/shortlist_data_access.dart';
import '../domain/strategy.dart';
import '../domain/strategy_data_access.dart';
import '../domain/subtask.dart';
import '../domain/subtask_data_access.dart';
import '../domain/todo.dart';
import '../domain/todo_data_access.dart';
import 'decay_window.dart';
import 'edit_item_page.dart';
import 'edit_strategy_page.dart';
import 'item_fields.dart';
import 'item_list.dart';
import 'list_page.dart';
import 'message.dart';
import 'routine_tile.dart';
import 'settings_page.dart';
import 'task_tile.dart';

/// What you are working on now, of every type. The items with the fewest days
/// left are first.
class ShortlistPage extends StatefulWidget {
  const ShortlistPage({
    super.key,
    required this.shortlist,
    required this.todos,
    required this.strategies,
    required this.subtasks,
    required this.routines,
    required this.settings,
    this.today = currentDay,
  });

  final ShortlistDataAccess shortlist;
  final TodoDataAccess todos;
  final StrategyDataAccess strategies;
  final SubtaskDataAccess subtasks;
  final RoutineDataAccess routines;
  final SettingsDataAccess settings;

  /// The current date. Tests can pass their own.
  final Day Function() today;

  @override
  State<ShortlistPage> createState() => _ShortlistPageState();
}

class _ShortlistPageState extends State<ShortlistPage> {
  late final _entries = widget.shortlist.watch();

  @override
  Widget build(BuildContext context) => ListPage(
    title: 'Shortlist',
    actions: [SettingsButton(settings: widget.settings)],
    list: (_) => LiveList(
      items: _entries,
      failed: 'Your shortlist could not be loaded',
      list: (_, entries) => _list(shortlistOrder(entries, widget.today())),
    ),
  );

  Widget _list(List<ShortlistEntry> entries) => entries.isEmpty
      ? const Message(
          title: 'Your shortlist is empty',
          detail:
              'Open a to-do, strategy, subtask or routine and tap the star '
              'to add it.',
        )
      : ListView.builder(
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return KeyedSubtree(
              key: ValueKey((entry.type, entry.item.id)),
              child: _row(context, entry),
            );
          },
        );

  Widget _row(BuildContext context, ShortlistEntry entry) {
    final circle = DecayButton(
      entry: entry,
      shortlist: widget.shortlist,
      today: widget.today,
    );
    final Item item = entry.item;
    return switch (item) {
      Todo() => TaskTile(
        type: 'to-do',
        task: item,
        tasks: widget.todos,
        shortlist: widget.shortlist,
        today: widget.today,
        kind: 'To-do',
        end: circle,
      ),
      Subtask() => TaskTile(
        type: 'subtask',
        task: item,
        tasks: widget.subtasks,
        shortlist: widget.shortlist,
        today: widget.today,
        kind: 'Subtask of ${entry.parentTitle}',
        end: circle,
      ),
      Routine() => RoutineTile(
        routine: item,
        routines: widget.routines,
        shortlist: widget.shortlist,
        today: widget.today,
        kind: 'Routine',
        end: circle,
      ),
      Strategy() => _strategyRow(
        context,
        item,
        kind: 'Strategy of ${entry.parentTitle}',
        end: circle,
      ),
      _ => throw StateError('$item cannot be shortlisted'),
    };
  }

  /// Closes a strategy and leaves its other fields as they are.
  Future<void> _close(BuildContext context, Strategy strategy) async {
    final messenger = ScaffoldMessenger.of(context);
    final closed = await tryToSave(
      messenger,
      () => widget.strategies.edit(
        strategy.id,
        title: strategy.title,
        status: StrategyStatus.closed,
        outcome: strategy.outcome,
        notes: strategy.notes ?? '',
        priority: strategy.priority,
        checkInDate: strategy.checkInDate,
      ),
    );
    if (!closed || !messenger.mounted) return;
    showUndo(
      messenger,
      '${EditOutcome.closed.label}: ${strategy.title}',
      () => widget.strategies.putBack(
        strategy.id,
        status: strategy.status,
        undo: true,
      ),
    );
  }

  Widget _strategyRow(
    BuildContext context,
    Strategy strategy, {
    required String kind,
    required Widget end,
  }) => ListTile(
    onTap: () => openStrategy(
      context,
      strategy,
      strategies: widget.strategies,
      shortlist: widget.shortlist,
      today: widget.today,
    ),
    leading: Checkbox(
      value: false,
      semanticLabel: 'Close',
      onChanged: (_) => _close(context, strategy),
    ),
    title: Text(strategy.title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: KindLine(
      kind: kind,
      detail: switch (strategy.checkInDate) {
        null => null,
        final date => Text(
          'check-in '
          '${describeDay(context, date, today: widget.today(), inSentence: true)}',
          style: strategy.isCheckInDue(widget.today())
              ? TextStyle(color: Theme.of(context).colorScheme.primary)
              : null,
        ),
      },
    ),
    trailing: rowEnd(
      strategy.priority == Priority.none ? null : Flags(strategy.priority),
      last: end,
    ),
  );
}
