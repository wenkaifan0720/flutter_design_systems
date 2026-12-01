// What keycap_ui 2.0.0 removes that one call still does: keycap_ui_200.dart calls them as before
// `dart fix --apply`, keycap_ui_200.dart.expect as after.
// ignore_for_file: unused_local_variable
import 'package:keycap_ui/keycap_parts.dart';

void calls() {
  final floors = KeycapTheme.tapTargets;
}
