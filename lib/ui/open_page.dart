import 'package:material_ui/material_ui.dart';

/// Opens [page] on top of the current one. Returns what it is closed with.
Future<T?> openPage<T>(BuildContext context, Widget page) {
  // Otherwise the keyboard opens again on the way back.
  FocusManager.instance.primaryFocus?.unfocus();
  return Navigator.push(context, MaterialPageRoute<T>(builder: (_) => page));
}
