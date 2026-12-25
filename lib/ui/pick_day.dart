import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';

/// Opens the date picker at [selected], or [today] if there is none. Returns
/// null when it is cancelled.
Future<Day?> pickDay(
  BuildContext context, {
  required Day? selected,
  required Day today,
}) async {
  DateTime date(Day day) => DateTime(day.year, day.month, day.day);
  final picked = await showDatePicker(
    context: context,
    initialDate: date(selected ?? today),
    currentDate: date(today),
    firstDate: DateTime(2000),
    lastDate: DateTime(2100, 12, 31),
  );
  return picked == null ? null : Day.of(picked);
}
