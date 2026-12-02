// What lacquer_ui 2.0.0 renames that a call still uses: lacquer_ui_200.dart calls it as before
// `dart fix --apply`, lacquer_ui_200.dart.expect as after.
// ignore_for_file: unused_local_variable
import 'package:lacquer_ui/lacquer_ui.dart';

void calls() {
  final frames = LacquerFrame.values;
}
