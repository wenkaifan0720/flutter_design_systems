import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:stint_pixel_art/stint_pixel_art.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintPixelArt(launch: launch, repository: repository),
    loadFonts: pixelLoadFonts,
  );
}
