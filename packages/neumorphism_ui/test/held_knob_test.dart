// The knob of a range slider while it is held: it comes closer to its groove and still stands out of it.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart' show neumorphicApp;
import 'support/painted.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('a held knob is still seen${dark ? ', dark' : ''}', (
      tester,
    ) async {
      debugDisableShadows = false;
      final frame = GlobalKey();
      late Color ground;
      await tester.pumpWidget(
        neumorphicApp(
          Center(
            child: RepaintBoundary(
              key: frame,
              child: Builder(
                builder: (context) {
                  ground = NeumorphicTheme.of(context).colors.background;
                  return ColoredBox(
                    color: ground,
                    child: SizedBox(
                      width: 300,
                      child: NeumorphicRangeSlider(
                        labelText: 'Price',
                        values: const RawRangeValues(.3, .7),
                        onChanged: (_) {},
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          dark: dark,
        ),
      );
      final knob = find.byWidgetPredicate(
        (widget) => widget is NeumorphicSurface && widget.round,
      );
      expect(knob, findsNWidgets(2));
      final box = tester.getRect(knob.first);
      final origin = tester.getTopLeft(find.byKey(frame));

      // How far the darkest and the lightest point round the knob are from each other, off the line.
      Future<int> relief() async {
        final pixels = await paintedPixels(tester, find.byKey(frame));
        final width = tester.getSize(find.byKey(frame)).width.round();
        var least = 255 * 3, most = 0;
        for (final at in [
          for (var d = 1.0; d <= 5; d++) ...[
            Offset(box.center.dx + box.width * .3, box.bottom - 3 + d),
            Offset(box.center.dx - box.width * .3, box.top + 3 - d),
          ],
        ]) {
          final spot = at - origin;
          final i = (spot.dy.round() * width + spot.dx.round()) * 4;
          final sum = pixels[i] + pixels[i + 1] + pixels[i + 2];
          if (sum < least) least = sum;
          if (sum > most) most = sum;
        }
        return most - least;
      }

      final rest = await relief();
      // The page keeps the values, so the knob stays where it is.
      final finger = await tester.startGesture(box.center);
      await finger.moveBy(const Offset(30, 0));
      await finger.moveBy(const Offset(-30, 0));
      await tester.pumpAndSettle();
      // The held one is drawn last, over the other.
      expect(tester.getRect(knob.last), box);
      final held = await relief();
      await finger.up();
      await tester.pumpAndSettle();
      debugDisableShadows = true;
      expect(rest, greaterThan(30));
      expect(held, lessThan(rest));
      expect(held, greaterThan(rest * .4));
    });
  }
}
