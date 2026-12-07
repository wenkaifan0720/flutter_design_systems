// The names material_expressive_ui 4.1.0 says in plain words. plain_names.dart calls them as before
// `dart fix --apply`, plain_names.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable
import 'package:material_expressive_ui/material_expressive_ui.dart';

void menu() {
  const menu = ExpressiveMenu(
    wordsStart: 16,
    entries: <ExpressiveMenuEntry>[],
    child: SizedBox(),
  );
  print(menu.wordsStart);
}
