import 'package:material_ui/material_ui.dart';

import '../domain/pin_limit.dart';
import '../domain/settings_data_access.dart';
import 'message.dart';
import 'open_page.dart';

/// Opens the settings.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key, required this.settings});

  final SettingsDataAccess settings;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Open settings',
    icon: const Icon(Icons.settings_outlined),
    onPressed: () => openPage<void>(context, SettingsPage(settings: settings)),
  );
}

/// The settings of the app. Each change is saved at once.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.settings});

  final SettingsDataAccess settings;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final _maxPins = widget.settings.watchMaxPins();

  Future<void> _setMaxPins(BuildContext context, int limit) => tryToSave(
    ScaffoldMessenger.of(context),
    () => widget.settings.setMaxPins(limit),
    explain: (error) =>
        error is TooManyPins ? _describeTooMany(error.types, limit) : null,
  );

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
    // Its own messenger, so a message here does not follow you back.
    child: Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: StreamBuilder(
        stream: _maxPins,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Message(
              title: 'Your settings could not be loaded',
              detail: '${snapshot.error}',
            );
          }
          return switch (snapshot.data) {
            null => const Center(child: CircularProgressIndicator()),
            final limit => ListView(children: [_pinLimit(context, limit)]),
          };
        },
      ),
    ),
  );

  Widget _pinLimit(BuildContext context, int limit) => ListTile(
    title: const Text('Pin limit'),
    subtitle: const Text('How many items you can pin on each page'),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Lower the limit',
          icon: const Icon(Icons.remove),
          onPressed: isValidMaxPins(limit - 1)
              ? () => _setMaxPins(context, limit - 1)
              : null,
        ),
        Text('$limit', style: Theme.of(context).textTheme.titleMedium),
        IconButton(
          tooltip: 'Raise the limit',
          icon: const Icon(Icons.add),
          onPressed: isValidMaxPins(limit + 1)
              ? () => _setMaxPins(context, limit + 1)
              : null,
        ),
      ],
    ),
  );
}

/// Says which pages have more pins than [limit].
String _describeTooMany(List<PinnableType> types, int limit) {
  final pages = [
    for (final type in types)
      switch (type) {
        PinnableType.todo => 'Inbox',
        PinnableType.goal => 'Goals',
        PinnableType.project => 'Projects',
        PinnableType.routine => 'Routines',
      },
  ];
  final names = pages.length == 1
      ? pages.single
      : '${pages.take(pages.length - 1).join(', ')} and ${pages.last}';
  return '$names ${pages.length == 1 ? 'has' : 'have'} more than $limit '
      'pins. Unpin something there first.';
}
