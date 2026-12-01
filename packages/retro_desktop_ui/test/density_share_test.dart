// A density is a share of the look's own room: the three steps, or an app's own share between them, each side held to
// a whole pixel.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() {
  test('the three steps are shares of the look\'s own room', () {
    expect(RetroDesktopDensity.standard.share, 1);
    expect(RetroDesktopDensity.comfortable.share, 1.2);
    expect(RetroDesktopDensity.compact.share, .8);
    final share = RetroDesktopDensity.compact.share;
    expect(RetroDesktopDensity(share), RetroDesktopDensity.compact);
  });

  test("an app's own share scales the room, each side to a whole pixel", () {
    const density = RetroDesktopDensity(.9);
    expect(density.horizontal, .9);
    expect(
      density.apply(const EdgeInsets.fromLTRB(7, 7, 10, 3), TextDirection.ltr),
      const EdgeInsets.fromLTRB(6, 6, 9, 3),
    );
  });
}
