import 'package:material_ui/material_ui.dart';

import '../domain/item.dart';
import 'message.dart';

/// The box at the bottom of a page for adding items. Enter or the add button
/// saves, and the keyboard stays open for the next one.
class AddBox extends StatefulWidget {
  const AddBox({
    super.key,
    required this.hint,
    required this.onAdd,
    this.controller,
    this.enabled = true,
    this.onChanged,
    this.above,
    this.buttons = const [],
  });

  final String hint;

  /// Saves an item with this title, exactly as typed. If it throws, the text
  /// stays in the box and a message says so.
  final Future<void> Function(String title) onAdd;

  /// Give one to read or set the text from outside.
  final TextEditingController? controller;
  final bool enabled;

  /// Runs after every change to the text, including when adding clears it.
  final VoidCallback? onChanged;

  /// Shown above the box.
  final Widget? above;

  /// Shown between the text and the add button.
  final List<Widget> buttons;

  @override
  State<AddBox> createState() => _AddBoxState();
}

class _AddBoxState extends State<AddBox> {
  TextEditingController? _own;
  var _adding = false;

  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final sent = _text.text;
    if (_adding || cleanTitle(sent).isEmpty) return;
    setState(() => _adding = true);
    final added = await tryToSave(
      ScaffoldMessenger.of(context),
      () => widget.onAdd(sent),
    );
    if (!mounted) return;
    setState(() {
      _adding = false;
      if (!added) return;
      // Keeps anything typed while it was being saved.
      final text = _text.text;
      final rest = text.startsWith(sent) ? text.substring(sent.length) : text;
      _text.value = TextEditingValue(
        text: rest,
        selection: TextSelection.collapsed(offset: rest.length),
      );
    });
    if (added) widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainer,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ?widget.above,
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    enabled: widget.enabled,
                    minLines: 1,
                    maxLines: 4,
                    // Not multiline, so the keyboard's Enter key adds.
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.done,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: widget.hint,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(12),
                    ),
                    onChanged: (_) {
                      setState(() {});
                      widget.onChanged?.call();
                    },
                    // Replaces the default, which closes the keyboard.
                    onEditingComplete: _add,
                  ),
                ),
                ...widget.buttons,
                IconButton.filled(
                  tooltip: 'Add',
                  icon: const Icon(Icons.add),
                  onPressed: widget.enabled && cleanTitle(_text.text).isNotEmpty
                      ? _add
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
