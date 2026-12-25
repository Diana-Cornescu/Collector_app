import 'package:material_ui/material_ui.dart';

import '../domain/database_status.dart';

/// Temporary page, replaced by quick capture in phase 2.
class StatusPage extends StatefulWidget {
  const StatusPage({super.key, required this.dataAccess});

  final DatabaseStatusDataAccess dataAccess;

  @override
  State<StatusPage> createState() => _StatusPageState();
}

class _StatusPageState extends State<StatusPage> {
  late final _status = widget.dataAccess.check();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Collector')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: FutureBuilder(
            future: _status,
            builder: (context, snapshot) => switch (snapshot.data) {
              null => const CircularProgressIndicator(),
              DatabaseReady(:final schemaVersion) => _Message(
                title: 'Database ready',
                detail: 'Version $schemaVersion',
              ),
              DatabaseFailed(:final cause) => _Message(
                title: 'The database could not be opened',
                detail: cause,
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        Text(detail, textAlign: TextAlign.center),
      ],
    );
  }
}
