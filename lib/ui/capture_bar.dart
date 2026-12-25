import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/draft_capture.dart';
import '../domain/priority.dart';
import '../domain/todo_data_access.dart';
import 'add_box.dart';
import 'item_fields.dart';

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

  Future<void> _add(String title) async {
    final sent = _draft;
    await widget.todos.add(sent);
    if (!mounted) return;
    setState(() {
      // Keeps anything chosen while it was being saved.
      if (_priority == sent.priority) _priority = Priority.none;
      if (_dueDate == sent.dueDate) _dueDate = null;
    });
  }

  @override
  Widget build(BuildContext context) => AddBox(
    hint: 'Add a to-do',
    controller: _text,
    enabled: _ready,
    onAdd: _add,
    onChanged: _saveDraft,
    above: switch (_dueDate) {
      null => null,
      final dueDate => DayChip(
        label: 'Due date',
        day: dueDate,
        today: widget.today(),
        onRemoved: () => _change(() => _dueDate = null),
      ),
    },
    buttons: [
      FlagButton(
        priority: _priority,
        onChanged: (priority) => _change(() => _priority = priority),
      ),
      DayButton(
        label: 'Due date',
        day: _dueDate,
        today: widget.today,
        onChanged: (dueDate) => _change(() => _dueDate = dueDate),
      ),
    ],
  );
}
