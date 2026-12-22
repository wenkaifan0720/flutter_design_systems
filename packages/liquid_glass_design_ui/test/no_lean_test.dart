import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A group whose newcomer comes out of its host without leaning it. Apple's search bar moves its field one way only as its
// close button comes out of it (fitted: ease-out cubic, 0.23 s); the container's lean (lean_test) belongs to other glass.
// Passes with lean: false.
void main() {
  SceneBinding.instance;
  for (final shown in [true, false]) {
    testWidgets(
      'a circle ${shown ? 'coming out of' : 'going back into'} a capsule: the far edge stays put',
      (t) async {
        await ready(t);
        Widget scene(bool shown) => stage(
          Center(
            child: SizedBox(
              width: 384,
              height: 48,
              child: GlassGroup(
                spacing: 12,
                lean: false,
                child: Stack(
                  children: [
                    const Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      right: 60,
                      child: Glass(child: SizedBox.expand()),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      width: 48,
                      height: 48,
                      child: Glass(
                        shown: shown,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          color: const Color(0xFFE0E0E0),
        );
        // The capsule's left edge along its middle row, to a tenth of a point (as fade_over_test measures it).
        double edge(Seen s) {
          final bg = s.at(const Offset(5, 240));
          for (var x = 20.0; x < 200; x += .1) {
            if ((s.at(Offset(x, 240)) - bg).abs() > 6) return x;
          }
          return -1;
        }

        await t.pumpWidget(scene(!shown));
        await t.pumpAndSettle();
        final home = edge(await see(t));
        await t.pumpWidget(scene(shown));
        // One frame at a time: only its edge is kept.
        final edges = <double>[];
        for (var i = 0; i < 60; i++) {
          edges.add(edge(await see(t)));
        }
        final drift = edges
            .map((e) => (e - home).abs())
            .reduce((a, b) => a > b ? a : b);
        expect(
          drift,
          lessThanOrEqualTo(.5),
          reason: 'home $home, edges $edges',
        );
      },
    );
  }
}
