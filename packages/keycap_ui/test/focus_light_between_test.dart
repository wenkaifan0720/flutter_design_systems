// A place that is chosen with the keyboard gets a key of its own, lit round its
// foot. While the key came up, half see-through, the whole light shone through
// it: the place was blue for a moment.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_parts.dart';
import 'package:keycap_ui/keycap_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a key that comes up with the focus is not filled with its '
        'light, ${brightness.name}', (tester) async {
      final theme = brightness == Brightness.light
          ? KeycapThemeData.light()
          : KeycapThemeData.dark();
      KeycapCapDecoration face(bool chosen) {
        final face = keycapKeyDecoration(theme, KeycapKind.alpha, {
          WidgetState.focused,
          if (chosen) WidgetState.selected,
        }, chosen: chosen);
        return chosen ? face : face.printed();
      }

      final picture = GlobalKey();
      // How much bluer than red the middle of the key is, from 0 to 255.
      Future<int> blue(double t) async {
        await tester.pumpWidget(
          KeycapApp(
            theme: theme,
            home: Center(
              child: RepaintBoundary(
                key: picture,
                child: ColoredBox(
                  color: theme.colors.background,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: KeycapCap(
                      key: UniqueKey(),
                      decoration: KeycapCapDecoration.lerp(
                        face(false),
                        face(true),
                        t,
                      ),
                      walls: keycapWalls(theme, 40),
                      child: const SizedBox(width: 160, height: 32),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        final box =
            picture.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = box.toImageSync();
        final bytes = (await tester.runAsync(() => image.toByteData()))!;
        final at =
            ((image.height ~/ 2 - 4) * image.width + image.width ~/ 2) * 4;
        image.dispose();
        return bytes.getUint8(at + 2) - bytes.getUint8(at);
      }

      final most = math.max(await blue(0), await blue(1));
      for (final t in [.15, .3, .5, .7, .85]) {
        expect(await blue(t), lessThanOrEqualTo(most + 8), reason: '$t');
      }
    });
  }
}
