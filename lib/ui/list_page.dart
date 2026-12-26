import 'package:material_ui/material_ui.dart';

/// A page with a list and, if things can be added here, a box below it for that.
class ListPage extends StatefulWidget {
  const ListPage({
    super.key,
    required this.title,
    this.actions = const [],
    required this.list,
    this.box,
    this.messengerKey,
  });

  final String title;

  /// Buttons at the top right.
  final List<Widget> actions;

  /// Built again when the app returns to the screen, because the date may have
  /// changed. The same goes for [box].
  final WidgetBuilder list;
  final WidgetBuilder? box;

  /// Lets the [actions] show messages above the box too.
  final GlobalKey<ScaffoldMessengerState>? messengerKey;

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title), actions: widget.actions),
    // Messages belong to the inner Scaffold, so they show above the box and not
    // over it.
    body: ScaffoldMessenger(
      key: widget.messengerKey,
      child: Column(
        children: [
          Expanded(
            // This context is below the outer Scaffold, which has already made
            // room for the keyboard.
            child: Builder(
              builder: (context) => MediaQuery.removePadding(
                context: context,
                removeBottom: true,
                child: Scaffold(body: widget.list(context)),
              ),
            ),
          ),
          ?widget.box?.call(context),
        ],
      ),
    ),
  );
}
