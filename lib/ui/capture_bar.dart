import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/draft_capture.dart';
import '../domain/item.dart';
import '../domain/priority.dart';
import '../domain/todo_data_access.dart';
import 'message.dart';
import 'todo_fields.dart';

/// The box for adding to-dos. Whatever is in it is saved as a draft on every
/// change, so nothing is lost if the app closes.
class CaptureBar extends StatefulWidget {
  const CaptureBar({
    super.key,
    required this.todos,
    required this.drafts,
    required this.today,
  });

  final TodoDataAccess todos;
  final DraftCaptureDataAccess drafts;
  final Day Function() today;

  @override
  State<CaptureBar> createState() => _CaptureBarState();
}

class _CaptureBarState extends State<CaptureBar> {
  final _text = TextEditingController();
  var _priority = Priority.none;
  Day? _dueDate;

  /// Off until the draft has been read, so it cannot replace new text.
  var _ready = false;
  var _adding = false;

  DraftCapture get _draft =>
      DraftCapture(title: _text.text, priority: _priority, dueDate: _dueDate);

  @override
  void initState() {
    super.initState();
    _readDraft();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _readDraft() async {
    var draft = const DraftCapture();
    try {
      draft = await widget.drafts.read();
    } catch (error) {
      debugPrint('The draft could not be read: $error');
    }
    if (!mounted) return;
    setState(() {
      _text.text = draft.title;
      _priority = draft.priority;
      _dueDate = draft.dueDate;
      _ready = true;
    });
  }

  /// A failure here is only logged: the text is still in the box, and a message
  /// on every letter would get in the way.
  Future<void> _saveDraft() async {
    final draft = _draft;
    try {
      await (draft.isEmpty ? widget.drafts.clear() : widget.drafts.save(draft));
    } catch (error) {
      debugPrint('The draft could not be saved: $error');
    }
  }

  void _change(VoidCallback change) {
    setState(change);
    _saveDraft();
  }

  Future<void> _add() async {
    final sent = _draft;
    if (_adding || cleanTitle(sent.title).isEmpty) return;
    setState(() => _adding = true);
    final added = await tryToSave(
      ScaffoldMessenger.of(context),
      () => widget.todos.add(sent),
    );
    if (!mounted) return;
    setState(() {
      _adding = false;
      if (!added) return;
      // Keeps anything typed or chosen while it was being saved.
      final text = _text.text;
      final rest = text.startsWith(sent.title)
          ? text.substring(sent.title.length)
          : text;
      _text.value = TextEditingValue(
        text: rest,
        selection: TextSelection.collapsed(offset: rest.length),
      );
      if (_priority == sent.priority) _priority = Priority.none;
      if (_dueDate == sent.dueDate) _dueDate = null;
    });
    if (added) await _saveDraft();
  }

  @override
  Widget build(BuildContext context) {
    final canAdd = _ready && cleanTitle(_text.text).isNotEmpty;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_dueDate case final dueDate?)
                DueDateChip(
                  dueDate: dueDate,
                  today: widget.today(),
                  onRemoved: () => _change(() => _dueDate = null),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      enabled: _ready,
                      minLines: 1,
                      maxLines: 4,
                      // Not multiline, so the keyboard's Enter key adds.
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.done,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Add a to-do',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(12),
                      ),
                      onChanged: (_) => _change(() {}),
                      // Replaces the default, which closes the keyboard.
                      onEditingComplete: _add,
                    ),
                  ),
                  FlagButton(
                    priority: _priority,
                    onChanged: (priority) =>
                        _change(() => _priority = priority),
                  ),
                  DueDateButton(
                    dueDate: _dueDate,
                    today: widget.today,
                    onChanged: (dueDate) => _change(() => _dueDate = dueDate),
                  ),
                  IconButton.filled(
                    tooltip: 'Add',
                    icon: const Icon(Icons.add),
                    onPressed: canAdd ? _add : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
