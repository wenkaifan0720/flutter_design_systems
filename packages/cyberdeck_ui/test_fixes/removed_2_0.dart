// What cyberdeck_ui 2.0.0 removes that one call still does: removed_2_0.dart calls them as before
// `dart fix --apply`, removed_2_0.dart.expect as after.
// ignore_for_file: unused_local_variable
import 'package:cyberdeck_ui/cyberdeck_parts.dart';

void calls(CyberdeckColors colors) {
  final ratio = cyberdeckContrast(colors.ink, colors.ground);
  final floors = CyberdeckTheme.tapTargets;
}
