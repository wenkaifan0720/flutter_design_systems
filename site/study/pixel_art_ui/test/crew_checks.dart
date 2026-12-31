import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:stint_pixel_art/stint_pixel_art.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'pixel_art_ui',
  app: (launch, repository) =>
      StintPixelArt(launch: launch, repository: repository),
  loadFonts: pixelLoadFonts,
);
