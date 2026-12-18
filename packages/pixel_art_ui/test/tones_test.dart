// Pixel's status tones stay apart in each palette, by day and by night,
// so a reader tells a success from a warning by its colour as well as by its
// mark (ui_core_test's DesignToneCheck).
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  test('the status tones stay apart', () {
    DesignToneSet set(Brightness brightness, PixelColors c) => DesignToneSet(
      palette: PixelThemeData.defaultPalette.label,
      brightness: brightness,
      tones: {
        'info': c.info.face,
        'success': c.success.face,
        'warning': c.warning.face,
        'danger': c.danger.face,
      },
    );
    const DesignToneCheck(label: 'Pixel').check([
      set(Brightness.light, PixelColors.day()),
      set(Brightness.dark, PixelColors.night()),
    ]).verify();
  });
}
