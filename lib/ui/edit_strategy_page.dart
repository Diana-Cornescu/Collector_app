import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/shortlist_data_access.dart';
import '../domain/strategy.dart';
import '../domain/strategy_data_access.dart';
import 'edit_item_page.dart';
import 'item_fields.dart';
import 'strategy_tile.dart';

/// Opens the edit page of [strategy]. Archiving and closing can be undone.
Future<void> openStrategy(
  BuildContext context,
  Strategy strategy, {
  required StrategyDataAccess strategies,
  required ShortlistDataAccess shortlist,
  required Day Function() today,
}) => openEditPage(
  context,
  EditStrategyPage(
    strategy: strategy,
    strategies: strategies,
    shortlist: shortlist,
    today: today,
  ),
  undo: (_) =>
      strategies.putBack(strategy.id, status: strategy.status, undo: true),
);

/// The edit page for a strategy: title, status, outcome, notes, flags and
/// check-in date. The status of an archived one is shown but cannot be changed.
class EditStrategyPage extends StatefulWidget {
  const EditStrategyPage({
    super.key,
    required this.strategy,
    required this.strategies,
    required this.shortlist,
    required this.today,
  });

  final Strategy strategy;
  final StrategyDataAccess strategies;
  final ShortlistDataAccess shortlist;
  final Day Function() today;

  @override
  State<EditStrategyPage> createState() => _EditStrategyPageState();
}

class _EditStrategyPageState extends State<EditStrategyPage> {
  late final _notes = TextEditingController(text: widget.strategy.notes);
  late var _status = widget.strategy.status;
  late var _outcome = widget.strategy.outcome;
  late var _priority = widget.strategy.priority;
  late var _checkInDate = widget.strategy.checkInDate;

  bool get _changed =>
      cleanNotes(_notes.text) != widget.strategy.notes ||
      _status != widget.strategy.status ||
      _outcome != widget.strategy.outcome ||
      _priority != widget.strategy.priority ||
      _checkInDate != widget.strategy.checkInDate;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditItemPage(
    type: 'strategy',
    item: widget.strategy,
    items: widget.strategies,
    shortlist: widget.shortlist,
    today: widget.today,
    fieldsChanged: _changed,
    onSave: (title) => widget.strategies.edit(
      widget.strategy.id,
      title: title,
      status: _status,
      outcome: _outcome,
      notes: _notes.text,
      priority: _priority,
      checkInDate: _checkInDate,
    ),
    savedOutcome: _status == StrategyStatus.closed && !widget.strategy.archived
        ? EditOutcome.closed
        : null,
    fields: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FlagAndDayFields(
          priority: _priority,
          onPriorityChanged: (priority) => setState(() => _priority = priority),
          dayLabel: 'Check-in date',
          day: _checkInDate,
          onDayChanged: (day) => setState(() => _checkInDate = day),
          today: widget.today,
        ),
        const SizedBox(height: 16),
        if (widget.strategy.archived)
          Titled(title: 'Status', child: Text(_status.label))
        else
          _Choice(
            title: 'Status',
            values: const [
              StrategyStatus.notTried,
              StrategyStatus.trying,
              StrategyStatus.closed,
            ],
            chosen: _status,
            label: (status) => status.label,
            onChanged: (status) => setState(() => _status = status),
          ),
        const SizedBox(height: 16),
        _Choice(
          title: 'Outcome (optional)',
          values: StrategyOutcome.values,
          chosen: _outcome,
          label: (outcome) => outcome.label,
          // Pressing the chosen one again clears it.
          onChanged: (outcome) =>
              setState(() => _outcome = _outcome == outcome ? null : outcome),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _notes,
          minLines: 3,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Notes',
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
      ],
    ),
  );
}

/// A few options side by side, of which at most one is chosen.
class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.values,
    required this.chosen,
    required this.label,
    required this.onChanged,
  });

  final String title;
  final List<T> values;
  final T? chosen;
  final String Function(T value) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Titled(
    title: title,
    child: Wrap(
      spacing: 8,
      children: [
        for (final value in values)
          ChoiceChip(
            label: Text(label(value)),
            selected: value == chosen,
            onSelected: (_) => onChanged(value),
          ),
      ],
    ),
  );
}
