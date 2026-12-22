import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The search field gives its room back while its close button fades into it: the field widens under the button and across the
// middle of the group as it swells, and moves smoothly all the way.
void main() {
  SceneBinding.instance;
  testWidgets(
    'a neighbour that widens under a piece fading out moves smoothly and comes home',
    (t) async {
      await ready(t);
      Widget scene(bool shown) => stage(
        Center(
          child: SizedBox(
            width: 400,
            height: 48,
            child: GlassGroup(
              spacing: 12,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    height: 48,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: shown ? 340 : 400),
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      builder: (context, w, _) => SizedBox(
                        width: w,
                        height: 48,
                        child: const Glass(child: SizedBox.expand()),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    width: 48,
                    height: 48,
                    child: Glass(shown: shown, child: const SizedBox.expand()),
                  ),
                ],
              ),
            ),
          ),
        ),
        color: const Color(0xFFE0E0E0),
      );
      // The capsule's left edge along its middle row, to a tenth of a point.
      double edge(Seen s) {
        final bg = s.at(const Offset(5, 240));
        for (var x = 2.0; x < 100; x += .1) {
          if ((s.at(Offset(x, 240)) - bg).abs() > 6) return x;
        }
        return -1;
      }

      await t.pumpWidget(scene(true));
      await t.pumpAndSettle();
      final home = edge(await see(t));
      await t.pumpWidget(scene(false));
      final edges = [home, for (final f in await film(t, 60)) edge(f)];
      for (var i = 1; i < edges.length; i++) {
        expect(
          (edges[i] - edges[i - 1]).abs(),
          lessThanOrEqualTo(2.5),
          reason: 'frame $i: $edges',
        );
      }
      expect(edges.last, closeTo(home, .5));
    },
  );
}
