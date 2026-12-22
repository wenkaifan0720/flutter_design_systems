import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The search field as it is: a capsule across the whole group at rest gives up 60 pt at its end over 0.23 s while a circle comes out
// of that end. With lean: false the capsule's far edge should stay put (Apple's search bar moves one way only).
void main() {
  SceneBinding.instance;
  for (final open in [true, false]) {
    testWidgets(
      'a centred capsule making room ${open ? 'for' : 'after'} a circle: the far edge stays put',
      (t) async {
        await ready(t);
        Widget scene(bool open) => stage(
          Center(
            child: SizedBox(
              width: 384,
              height: 48,
              child: GlassGroup(
                spacing: 12,
                lean: false,
                child: Stack(
                  children: [
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 230),
                      curve: Curves.easeOutCubic,
                      left: 0,
                      top: 0,
                      bottom: 0,
                      right: open ? 60 : 0,
                      child: const Glass(child: SizedBox.expand()),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      width: 48,
                      height: 48,
                      child: Glass(shown: open, child: const SizedBox.expand()),
                    ),
                  ],
                ),
              ),
            ),
          ),
          color: const Color(0xFFE0E0E0),
        );
        double edge(Seen s) {
          final bg = s.at(const Offset(5, 240));
          for (var x = 10.0; x < 200; x += .1) {
            if ((s.at(Offset(x, 240)) - bg).abs() > 6) return x;
          }
          return -1;
        }

        await t.pumpWidget(scene(!open));
        await t.pumpAndSettle();
        final home = edge(await see(t));
        await t.pumpWidget(scene(open));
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
