import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Glass that fades out while it lies over its neighbour in a group (the search field, whose close button fades back into it):
// the neighbour swells towards it, passes its own size once on the way back and settles, every step small.
void main() {
  SceneBinding.instance;
  testWidgets(
    'a piece fading out over its neighbour: the neighbour moves smoothly and comes home',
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
                  const Positioned.fill(child: Glass(child: SizedBox.expand())),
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
      final edges = [for (final f in await film(t, 60)) edge(f)];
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
