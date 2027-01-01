import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Two fingers on a trackpad that pull a list past its end: .07 of their way with a Mac's sizes, as SwiftUI's on a Mac (14 points for 200, 28 for 400);
// with an iPad's as an iPad's.
void main() {
  for (final device in GlassDevice.values) {
    for (final large in [false, true]) {
      testWidgets(
        'two fingers past the end, ${device.name}${large ? ', under a large title' : ''}',
        (t) async {
          await ready(t, size: const Size(900, 600));
          final list = ScrollController();
          addTearDown(list.dispose);
          await t.pumpWidget(
            GlassApp(
              device: device,
              home: GlassBarRoom(
                bar: GlassNavigationBar(
                  title: const Text('Trees'),
                  large: large,
                  controller: list,
                ),
                builder: (context, top) => ListView(
                  controller: list,
                  padding: EdgeInsets.only(top: top),
                  children: [
                    for (var i = 0; i < 40; i++)
                      SizedBox(height: 40, child: Text('$i')),
                  ],
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
          final end = list.position.maxScrollExtent,
              desk = device == GlassDevice.desktop;
          for (final (start, side) in [(0.0, 1.0), (end, -1.0)]) {
            list.jumpTo(start);
            await t.pump();
            final fingers = await t.createGesture(
              kind: PointerDeviceKind.trackpad,
            );
            const at = Offset(450, 400);
            await fingers.panZoomStart(at);
            double past() => (list.offset - start) * -side;
            Future<void> to(double way) async {
              await fingers.panZoomUpdate(at, pan: Offset(0, side * way));
              await t.pump(const Duration(milliseconds: 16));
            }

            for (var way = 20.0; way <= 400; way += 20) {
              await to(way);
              if (way == 160) {
                expect(
                  past(),
                  desk ? inInclusiveRange(9.5, 11.5) : greaterThan(60),
                );
              }
            }
            expect(
              past(),
              desk ? inInclusiveRange(26.5, 28.1) : greaterThan(140),
            );
            // Back the same way.
            await to(200);
            expect(
              past(),
              desk ? inInclusiveRange(12.5, 14.1) : greaterThan(70),
            );
            // The first 20 went by before the list had them.
            await to(20);
            expect(past(), moreOrLessEquals(0, epsilon: .5));
            await fingers.panZoomEnd();
            await t.pumpAndSettle();
          }
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }
  }
}
