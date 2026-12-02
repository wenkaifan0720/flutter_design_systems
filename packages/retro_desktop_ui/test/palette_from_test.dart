// RetroDesktopThemeData.from: the app's primary is the highlight and its surface the machine's grey, each as given;
// the roles not given are derived from them, with no colour moved toward a contrast number.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() {
  for (final (primary, surface, brightness) in const [
    (Color(0xff803b1c), Color(0xff2255aa), Brightness.light),
    (Color(0xffffcc00), Color(0xffe5dfcf), Brightness.dark),
    (Color(0xff66ccff), null, Brightness.light),
    (Color(0xffcc2244), null, Brightness.dark),
  ]) {
    test(
      '$primary over ${surface ?? 'the default grey'} by ${brightness.name}: '
      'both used as given',
      () {
        final c = RetroDesktopThemeData.from(
          primary: primary,
          brightness: brightness,
          surface: surface,
        ).colors;
        expect(c.highlight, primary);
        expect(
          c.platinum,
          surface ?? RetroDesktopThemeData.classic(brightness).colors.platinum,
        );
        expect(c.brightness, brightness);
      },
    );
  }
}
