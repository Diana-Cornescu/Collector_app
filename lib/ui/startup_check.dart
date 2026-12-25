import 'package:material_ui/material_ui.dart';

import '../domain/database_status.dart';
import 'message.dart';

/// Shows [child] once the database is open, or what went wrong.
class StartupCheck extends StatefulWidget {
  const StartupCheck({
    super.key,
    required this.dataAccess,
    required this.child,
  });

  final DatabaseStatusDataAccess dataAccess;
  final Widget child;

  @override
  State<StartupCheck> createState() => _StartupCheckState();
}

class _StartupCheckState extends State<StartupCheck> {
  late final _status = widget.dataAccess.check();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _status,
    builder: (context, snapshot) => switch (snapshot.data) {
      DatabaseReady() => widget.child,
      null => const Scaffold(body: Center(child: CircularProgressIndicator())),
      DatabaseFailed(:final cause) => Scaffold(
        appBar: AppBar(title: const Text('Collector')),
        body: Message(title: 'The database could not be opened', detail: cause),
      ),
    },
  );
}
