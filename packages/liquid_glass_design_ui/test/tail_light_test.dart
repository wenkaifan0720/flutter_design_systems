import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The light in a popover's tail, on flat pages. The levels are those of Apple's popover on the same pages (doc/provenance.md, `gathered`).
void main() {
  SceneBinding.instance;
  const button = Key('button');

  for (final (dark, page, body, far, half, near) in [
    (false, 0, 135, 142, 148, 157),
    (false, 64, 168, 173, 177, 183),
    (false, 128, 200, 202, 204, 207),
    (true, 0, 32, 35, 37, 43),
    (true, 64, 83, 85, 86, 90),
  ]) {
    testWidgets(
      'the tail gets lighter towards its tip, ${dark ? 'dark' : 'light'} on $page',
      (t) async {
        await ready(t);
        t.view
          ..devicePixelRatio = 3
          ..physicalSize = const Size(1320, 1440);
        await t.pumpWidget(
          stage(
            Overlay.wrap(
              child: Center(
                child: GlassPopover(
                  open: true,
                  content: (context) => const SizedBox(width: 144, height: 100),
                  child: const SizedBox(key: button, width: 66, height: 34),
                ),
              ),
            ),
            color: Color.fromARGB(255, page, page, page),
            brightness: dark ? Brightness.dark : Brightness.light,
          ),
        );
        await t.pumpAndSettle();
        final seen = await see(t);
        final tip = t.getRect(find.byKey(button)).topCenter;
        double at(double above) => seen.at((tip - Offset(0, above)) * 3);
        for (final (above, level) in [
          (42.0, body),
          (17.0, far),
          (10.3, half),
          (3.7, near),
        ]) {
          expect(
            at(above),
            // At the tip the lines along both sides are near.
            closeTo(level, above < 5 ? 5 : 3),
            reason: '$above points above the tip',
          );
        }
      },
    );
  }
}
