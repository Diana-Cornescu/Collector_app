import 'dart:async';

import 'package:collector/domain/pin_limit.dart';
import 'package:collector/domain/settings_data_access.dart';
import 'package:collector/domain/shortlist.dart';

/// Keeps the settings in memory, so screen tests need no database.
class FakeSettingsDataAccess implements SettingsDataAccess {
  FakeSettingsDataAccess({
    this.maxPins = defaultMaxPins,
    this.pins = const {},
    this.decayDays = defaultDecayDays,
  });

  int maxPins;
  int decayDays;

  /// How many items of each type are pinned.
  Map<PinnableType, int> pins;

  /// While true, every change fails and nothing is saved.
  bool failing = false;

  final _changes = StreamController<void>.broadcast(sync: true);

  @override
  Stream<int> watchMaxPins() => _watch(() => maxPins);

  @override
  Stream<int> watchDecayDays() => _watch(() => decayDays);

  Stream<int> _watch(int Function() value) => Stream.multi((listener) {
    listener.add(value());
    final changes = _changes.stream.listen((_) => listener.add(value()));
    listener.onCancel = changes.cancel;
  });

  @override
  Future<void> setMaxPins(int limit) async {
    if (failing) throw StateError('storage unavailable');
    final full = [
      for (final type in PinnableType.values)
        if ((pins[type] ?? 0) > limit) type,
    ];
    if (full.isNotEmpty) throw TooManyPins(full);
    maxPins = limit;
    _changes.add(null);
  }

  @override
  Future<void> setDecayDays(int days) async {
    if (failing) throw StateError('storage unavailable');
    decayDays = days;
    _changes.add(null);
  }
}
