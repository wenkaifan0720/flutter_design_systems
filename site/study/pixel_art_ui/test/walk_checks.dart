import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:stint_pixel_art/design/theme.dart' show siteStyles;
import 'package:stint_pixel_art/stint_pixel_art.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintPixelArt(launch: launch, repository: repository),
  loadFonts: pixelLoadFonts,
  design: 'pixel_art_ui',
  styles: siteStyles.keys.toList(),
  notLarge: const {'chunky': 'its letters are half as large again already'},
);
