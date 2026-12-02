import 'package:gloss_ui/gloss_ui.dart' show glossLoadFonts;

import 'design/presets/porcelain.dart';

Future<void>? _fonts;
Future<void> loadGlossSiteFonts() => _fonts ??= Future.wait([
  glossLoadFonts(),
  loadPorcelainFonts(asset: 'packages/stint_gloss/assets/IBMPlexSans.ttf'),
]).then((_) {});
