// ui_core names an app reaches through pixel_art_ui alone, called as ui_core named them before its 3.x renames.
// dart fix follows no re-export, so lib/fix_data/ui_core.yaml lists their fixes under pixel_art_ui's libraries.
// ui_core_names.dart calls them as before `dart fix --apply`, ui_core_names.dart.expect as after.
// ignore_for_file: unused_local_variable
import 'package:flutter/widgets.dart';
import 'package:pixel_art_ui/pixel_art_parts.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void calls(RawTapTargets targets) {
  final style = PixelStyle.from(
    fill: const Color(0xFF4660E6),
    foreground: const Color(0xFFFFFFFF),
    edge: const Color(0xFF1B1A3A),
  );
  final touch = targets.floorFor(RawInput.touch);
  final here = targets.floorOn();
}
