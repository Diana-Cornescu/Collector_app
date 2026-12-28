import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/item.dart';
import '../domain/pinnable_item.dart';
import '../domain/shortlist_data_access.dart';
import 'confirm.dart';
import 'decay_notice.dart';
import 'message.dart';
import 'open_page.dart';
import 'pin_button.dart';
import 'shortlist_button.dart';

/// What happened to an item on its edit page, besides being edited.
enum EditOutcome {
  archived('Archived'),

  /// Saved with a status that archives it.
  closed('Closed'),
  putBack('Put back'),
  deleted('Deleted');

  const EditOutcome(this.label);

  final String label;
}

/// What an edit page closes with if the item left its list. [name] is the
/// item's latest name, and [pinned] is whether it was pinned until then.
typedef EditResult = ({EditOutcome outcome, String name, bool pinned});

/// Opens [page], which closes with an [EditResult] or null. Afterwards, says so
/// if the item left its list. Archiving and closing can be undone with [undo],
/// which gets that result.
Future<void> openEditPage(
  BuildContext context,
  Widget page, {
  required Future<void> Function(EditResult result) undo,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final result = await openPage<EditResult>(context, page);
  if (result == null || !messenger.mounted) return;
  final what = '${result.outcome.label}: ${result.name}';
  switch (result.outcome) {
    case EditOutcome.archived || EditOutcome.closed:
      showUndo(messenger, what, () => undo(result));
    case EditOutcome.putBack || EditOutcome.deleted:
      showNotice(messenger, what);
  }
}

/// Opens the edit page of the item whose own page this is on. Closes that page
/// too, with the same [EditResult], if the item left its list.
class EditButton extends StatelessWidget {
  const EditButton({super.key, required this.type, required this.page});

  /// What the item is, such as "goal".
  final String type;
  final Widget Function() page;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Edit $type',
    icon: const Icon(Icons.edit_outlined),
    onPressed: () async {
      final result = await openPage<EditResult>(context, page());
      if (result != null && context.mounted) Navigator.pop(context, result);
    },
  );
}

/// Changes, archives, puts back or deletes one item, or adds a new one. Closes
/// with an [EditResult], or with null if the item is still where it was.
///
/// The title is handled here. The type's own fields are given as [fields].
class EditItemPage extends StatefulWidget {
  const EditItemPage({
    super.key,
    required this.type,
    required this.item,
    required this.items,
    required this.fields,
    required this.fieldsChanged,
    required this.onSave,
    this.titleOptional = false,
    this.fieldsSuffice = true,
    this.pins,
    this.shortlist,
    this.today = currentDay,
    this.savedOutcome,
    this.deleteWarning,
  });

  /// What the item is, such as "to-do".
  final String type;

  /// Null for a new one, which can only be saved.
  final Item? item;
  final ItemDataAccess items;

  /// Shown below the title.
  final Widget fields;

  /// Whether [fields] hold changes that are not saved.
  final bool fieldsChanged;

  /// Saves this title together with the [fields].
  final Future<void> Function(String title) onSave;

  /// Whether the title can be left blank. If so, [fieldsSuffice] says whether
  /// the [fields] hold enough to save without one.
  final bool titleOptional;
  final bool fieldsSuffice;

  /// Shows a pin button that uses this, for types that are pinned here.
  final PinnableDataAccess? pins;

  /// Shows a shortlist button that uses this, for types that can be on it.
  final ShortlistDataAccess? shortlist;
  final Day Function() today;

  /// What saving does to the item, if more than editing it.
  final EditOutcome? savedOutcome;

  /// What else is deleted with the item.
  final String? deleteWarning;

  @override
  State<EditItemPage> createState() => _EditItemPageState();
}

class _EditItemPageState extends State<EditItemPage> {
  late final _title = TextEditingController(text: widget.item?.title);
  late var _pinned = switch (widget.item) {
    PinnableItem(:final pinned) => pinned,
    _ => false,
  };
  var _busy = false;

  bool get _hasTitle => cleanTitle(_title.text).isNotEmpty;

  bool get _complete =>
      _hasTitle || (widget.titleOptional && widget.fieldsSuffice);

  bool get _changed =>
      cleanTitle(_title.text) != (widget.item?.title ?? '') ||
      widget.fieldsChanged;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  /// Runs [change], then closes the page with [result] if it worked.
  Future<void> _finish(
    BuildContext context,
    Future<void> Function() change, [
    EditResult? result,
  ]) async {
    if (_busy) return;
    setState(() => _busy = true);
    final worked = await tryToSave(ScaffoldMessenger.of(context), change);
    if (!mounted) return;
    setState(() => _busy = false);
    if (worked) Navigator.pop(this.context, result);
  }

  Future<void> _save(BuildContext context) => _finish(
    context,
    () => widget.onSave(_title.text),
    switch (widget.savedOutcome) {
      final outcome? => (
        outcome: outcome,
        name: cleanTitle(_title.text),
        pinned: _pinned,
      ),
      null => null,
    },
  );

  /// Archives the item, or puts it back if it is archived.
  Future<void> _move(BuildContext context, Item item) async {
    if (_changed && !await _confirmDiscard()) return;
    if (!context.mounted) return;
    final Item(:id, :name, :archived) = item;
    await _finish(
      context,
      () => archived ? widget.items.putBack(id) : widget.items.archive(id),
      (
        outcome: archived ? EditOutcome.putBack : EditOutcome.archived,
        name: name,
        pinned: _pinned,
      ),
    );
  }

  Future<void> _delete(BuildContext context, Item item) async {
    final confirmed = await confirmDelete(
      context,
      type: widget.type,
      title: item.name,
      warning: widget.deleteWarning,
    );
    if (!confirmed || !context.mounted) return;
    await _finish(context, () => widget.items.delete(item.id), (
      outcome: EditOutcome.deleted,
      name: item.name,
      pinned: _pinned,
    ));
  }

  Future<bool> _confirmDiscard() => confirm(
    context,
    title: widget.item == null
        ? 'Discard this ${widget.type}?'
        : 'Discard your changes?',
    text: widget.item == null
        ? 'It has not been saved.'
        : 'The changes you made to this ${widget.type} have not been saved.',
    action: 'Discard',
  );

  Future<void> _leave() async {
    if (await _confirmDiscard() && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_changed,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _leave();
    },
    // Its own messenger, so a message here does not follow you back.
    child: ScaffoldMessenger(child: Builder(builder: _page)),
  );

  Widget _page(BuildContext context) => Scaffold(
    appBar: AppBar(
      // Smaller on a small phone, where the buttons leave little room.
      title: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          widget.item == null ? 'New ${widget.type}' : 'Edit ${widget.type}',
        ),
      ),
      actions: [
        if (widget.item case final item?) ...[
          if (widget.shortlist case final shortlist? when !item.archived)
            ShortlistButton(
              item: item,
              shortlist: shortlist,
              today: widget.today,
            ),
          if (widget.pins case final pins?)
            PinButton(
              type: widget.type,
              id: item.id,
              pinned: _pinned,
              items: pins,
              onChanged: (pinned) => setState(() => _pinned = pinned),
            ),
          IconButton(
            tooltip: item.archived ? 'Put back' : 'Archive',
            icon: Icon(
              item.archived ? Icons.unarchive_outlined : Icons.archive_outlined,
            ),
            onPressed: () => _move(context, item),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outlined),
            onPressed: () => _delete(context, item),
          ),
        ],
      ],
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if ((widget.shortlist, widget.item)
              case (final shortlist?, final item?) when !item.archived)
            DecayNotice(item: item, shortlist: shortlist, today: widget.today),
          TextField(
            controller: _title,
            minLines: 1,
            maxLines: null,
            // Not multiline, so Enter closes the keyboard, or moves on to the
            // fields if the title is optional.
            keyboardType: TextInputType.text,
            textInputAction: widget.titleOptional
                ? TextInputAction.next
                : TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: widget.titleOptional ? 'Title (optional)' : 'Title',
              border: const OutlineInputBorder(),
              errorText: _hasTitle || widget.titleOptional
                  ? null
                  : 'A ${widget.type} needs a title',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          widget.fields,
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _changed && _complete && !_busy
                ? () => _save(context)
                : null,
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}
