import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/item.dart';
import '../domain/shortlist.dart';
import '../domain/shortlist_data_access.dart';
import 'decay_circle.dart';

/// Says so if an item is on the shortlist for more or fewer days than usual.
/// Shows nothing otherwise.
class DecayNotice extends StatefulWidget {
  const DecayNotice({
    super.key,
    required this.item,
    required this.shortlist,
    required this.today,
  });

  final Item item;
  final ShortlistDataAccess shortlist;
  final Day Function() today;

  @override
  State<DecayNotice> createState() => _DecayNoticeState();
}

class _DecayNoticeState extends State<DecayNotice> {
  late final _entry = widget.shortlist.watch().map(
    (entries) => entries.where((entry) => entry.isOf(widget.item)).firstOrNull,
  );

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _entry,
    builder: (context, snapshot) => switch (snapshot.data) {
      final entry?
          when entry.decay != Decay.usual && entry.isListed(widget.today()) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            spacing: 8,
            children: [
              DecaySign(entry.decay, size: 20),
              Expanded(
                child: Text(
                  '${describeDecay(entry.decay)}: '
                  'stays ${describeDays(entry.days)} '
                  'instead of ${entry.defaultDays}',
                ),
              ),
            ],
          ),
        ),
      _ => const SizedBox.shrink(),
    },
  );
}
