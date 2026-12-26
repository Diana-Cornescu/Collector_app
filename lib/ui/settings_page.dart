import 'package:material_ui/material_ui.dart';

import '../domain/pin_limit.dart';
import '../domain/settings_data_access.dart';
import '../domain/shortlist.dart';
import 'item_list.dart';
import 'join_lists.dart';
import 'message.dart';
import 'number_stepper.dart';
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
  /// The pin limit and the decay, in this order.
  late final _numbers = joinLists([
    widget.settings.watchMaxPins().map((limit) => [limit]),
    widget.settings.watchDecayDays().map((days) => [days]),
  ]);

  Future<void> _setMaxPins(BuildContext context, int limit) => tryToSave(
    ScaffoldMessenger.of(context),
    () => widget.settings.setMaxPins(limit),
    explain: (error) =>
        error is TooManyPins ? _describeTooMany(error.types, limit) : null,
  );

  Future<void> _setDecayDays(BuildContext context, int days) => tryToSave(
    ScaffoldMessenger.of(context),
    () => widget.settings.setDecayDays(days),
  );

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
    // Its own messenger, so a message here does not follow you back.
    child: Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: LiveList(
        items: _numbers,
        failed: 'Your settings could not be loaded',
        list: (context, numbers) => ListView(
          children: [
            ListTile(
              title: const Text('Pin limit'),
              subtitle: const Text('How many items you can pin on each page'),
              trailing: NumberStepper(
                value: numbers[0],
                lower: 'Lower the limit',
                raise: 'Raise the limit',
                isValid: isValidMaxPins,
                onChanged: (limit) => _setMaxPins(context, limit),
              ),
            ),
            ListTile(
              title: const Text('Decay'),
              subtitle: const Text(
                'How many days something stays on the shortlist',
              ),
              trailing: NumberStepper(
                value: numbers[1],
                lower: 'Fewer days',
                raise: 'More days',
                isValid: isValidDecayDays,
                onChanged: (days) => _setDecayDays(context, days),
              ),
            ),
          ],
        ),
      ),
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
      'pins. Unpin some first.';
}
