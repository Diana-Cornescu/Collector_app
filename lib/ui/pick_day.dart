import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';

/// Opens the date picker at [selected], or [today] if there is none. Days after
/// today can be picked only with [allowFuture]. Returns null when it is cancelled.
Future<Day?> pickDay(
  BuildContext context, {
  required Day? selected,
  required Day today,
  bool allowFuture = true,
}) async {
  DateTime date(Day day) => DateTime(day.year, day.month, day.day);
  final last = allowFuture ? Day(2100, 12, 31) : today;
  final initial = selected ?? today;
  final picked = await showDatePicker(
    context: context,
    initialDate: date(initial.compareTo(last) > 0 ? last : initial),
    currentDate: date(today),
    firstDate: DateTime(2000),
    lastDate: date(last),
  );
  return picked == null ? null : Day.of(picked);
}
