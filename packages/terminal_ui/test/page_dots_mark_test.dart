// Another page's dot is a mark you can make out: a ring as wide as the
// shown page's disc, at least 3:1 on the ground in light and dark.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';

double _lum(int r, int g, int b) {
  double ch(int v) {
    final c = v / 255;
    return c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4) * 1.0;
  }

  return 0.2126 * ch(r) + 0.7152 * ch(g) + 0.0722 * ch(b);
}

void main() {
  setUpAll(loadFaces);

  for (final dark in [false, true]) {
    testWidgets('page dots, ${dark ? 'dark' : 'light'}', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        TermApp(
          theme: dark ? TermThemeData.dark() : TermThemeData.light(),
          home: Center(
            child: RepaintBoundary(
              key: key,
              child: Builder(
                builder: (context) => ColoredBox(
                  color: TermTheme.of(context).background,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: TermPageDots(count: 2, index: 0),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      const scale = 4.0;
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(key),
      );
      final (bytes, w, h) = (await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: scale);
        final data = await image.toByteData(
          format: ui.ImageByteFormat.rawStraightRgba,
        );
        final size = (image.width, image.height);
        image.dispose();
        return (data!, size.$1, size.$2);
      }))!;
      double lum(int x, int y) {
        final i = (y * w + x) * 4;
        return _lum(
          bytes.getUint8(i),
          bytes.getUint8(i + 1),
          bytes.getUint8(i + 2),
        );
      }

      final ground = lum(1, 1);
      // Each dot's ink: the pixels off the ground, its box and its most
      // contrasting pixel.
      (double, double, double) ink(int from, int to) {
        var top = h, bottom = -1, left = w, right = -1;
        var best = 1.0;
        for (var y = 0; y < h; y++) {
          for (var x = from; x < to; x++) {
            final l = lum(x, y);
            final r =
                (math.max(l, ground) + 0.05) / (math.min(l, ground) + 0.05);
            if (r > 1.2) {
              top = math.min(top, y);
              bottom = math.max(bottom, y);
              left = math.min(left, x);
              right = math.max(right, x);
            }
            best = math.max(best, r);
          }
        }
        return ((right - left + 1) / scale, (bottom - top + 1) / scale, best);
      }

      final (shownW, shownH, _) = ink(0, w ~/ 2);
      final (otherW, otherH, otherContrast) = ink(w ~/ 2, w);
      expect(otherContrast, greaterThanOrEqualTo(3));
      expect(otherW, greaterThanOrEqualTo(shownW * 0.8));
      expect(otherH, greaterThanOrEqualTo(shownH * 0.8));
    });
  }
}
