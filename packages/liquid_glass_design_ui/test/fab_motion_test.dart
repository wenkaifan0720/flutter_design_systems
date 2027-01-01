import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// A button that parts into drops along a bar to its left, over a photo. Each drop comes out of the glass next to it and goes back into it,
// so the glass reaches out from the button frame by frame and nothing shows up apart from it; closed, nothing is left of them; turned back
// on the way, they turn at once. On a desktop with a mouse, on a phone with a finger, light and dark.
class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 18,
    child: ColoredBox(color: Color(0xFF333333)),
  );
}

void main() {
  SceneBinding.instance;
  final photo = MemoryImage(
    File('example/assets/meadow.jpg').readAsBytesSync(),
  );

  for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
    for (final dark in [false, true]) {
      testWidgets(
        'drops part from a button and go back into it, ${platform.name}, ${dark ? 'dark' : 'light'}',
        (t) async {
          await ready(t);
          var open = false;
          await t.pumpWidget(
            stage(
              RawPlatformScope(
                platform: platform,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image(image: photo, fit: BoxFit.cover),
                    ),
                    Positioned(
                      right: 30,
                      top: 120,
                      child: StatefulBuilder(
                        builder: (context, set) => GlassFab(
                          open: open,
                          onOpenChanged: (on) => set(() => open = on),
                          direction: AxisDirection.left,
                          diameter: 48,
                          semanticLabel: 'More',
                          icon: const SizedBox.square(
                            dimension: 20,
                            child: ColoredBox(color: Color(0xFFFFFFFF)),
                          ),
                          actions: [
                            for (final label in ['You', 'Places', 'Home'])
                              GlassFabAction(
                                icon: const _Mark(),
                                label: label,
                                onPressed: () {},
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              brightness: dark ? Brightness.dark : Brightness.light,
            ),
          );
          await t.runAsync(
            () => precacheImage(photo, t.element(find.byType(Image))),
          );
          await t.pumpAndSettle();
          final rest = await see(t),
              button = t.getRect(find.byType(GlassButton).first);
          // How far to the left the glass reaches.
          double reach(Seen s) => math.min(
            s.changed(rest, by: 6) == Rect.zero
                ? button.left
                : s.changed(rest, by: 6).left,
            button.left,
          );
          Future<List<double>> film(int n) async => [
            for (var i = 0; i < n; i++) reach(await see(t)),
          ];
          Future<void> press() async {
            final g = platform == TargetPlatform.macOS
                ? await t.createGesture(kind: PointerDeviceKind.mouse)
                : await t.createGesture();
            await g.down(button.center);
            await see(t);
            await g.up();
            if (platform == TargetPlatform.macOS) await g.removePointer();
          }

          void outwards(List<double> edges, String what) {
            for (var i = 1; i < edges.length; i++) {
              expect(
                edges[i - 1] - edges[i],
                lessThan(24),
                reason:
                    '$what, frame $i: from ${edges[i - 1]} to ${edges[i]}, glass shows up apart from the glass it comes out of',
              );
            }
            expect(
              edges.last,
              // Three actions of 48, or of 28 on a Mac, 12 apart.
              lessThan(
                button.left - (platform == TargetPlatform.macOS ? 110 : 150),
              ),
              reason: '$what: open',
            );
          }

          await press();
          outwards(await film(60), 'opening');

          await press();
          final closing = await film(60);
          for (var i = 40; i < 60; i++) {
            expect(
              closing[i],
              greaterThanOrEqualTo(button.left - 2),
              reason: 'frame $i of the close: nothing is left of the drops',
            );
          }

          await press();
          await film(60);
          await press();
          final turned = await film(9);
          await press();
          final back = await film(60);
          outwards([...turned, ...back], 'turned back as it closes');
          final nearest = back.indexOf(back.reduce(math.max));
          expect(
            nearest,
            lessThan(6),
            reason:
                'turned back, the drops turn at once (they turned $nearest frames later)',
          );
        },
      );
    }
  }
}
