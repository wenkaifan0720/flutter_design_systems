// ui_core names an app reaches through hologram_ui alone, called as ui_core named them before its 3.x renames.
// dart fix follows no re-export, so lib/fix_data/ui_core.yaml lists their fixes under hologram_ui's library.
// ui_core_names.dart calls them as before `dart fix --apply`, ui_core_names.dart.expect as after.
// ignore_for_file: unused_local_variable
import 'package:hologram_ui/hologram_ui.dart';

void calls(RawTapTargets targets) {
  final style = RawStyle.from(
    fill: const Color(0xFF071A1F),
    foreground: const Color(0xFFE6FBFF),
    edge: const Color(0xFF6FE7F7),
  );
  final here = targets.floorOn();
}
