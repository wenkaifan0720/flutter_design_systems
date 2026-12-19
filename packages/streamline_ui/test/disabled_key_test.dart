// A key that takes no press reads as unavailable by day and by night: its
// legend comes within 3:1 of its face, where a live key's stands clear.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

double _lum(int r, int g, int b) {
  double ch(int v) {
    final c = v / 255;
    return c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4) * 1.0;
  }

  return 0.2126 * ch(r) + 0.7152 * ch(g) + 0.0722 * ch(b);
}

void main() {
  for (final night in [false, true]) {
    for (final live in [true, false]) {
      testWidgets('${live ? 'live' : 'off'} ${night ? 'night' : 'day'}', (
        tester,
      ) async {
        final key = GlobalKey();
        await tester.pumpWidget(
          StreamlineApp(
            theme: night
                ? StreamlineThemeData.night()
                : StreamlineThemeData.day(),
            home: Center(
              child: RepaintBoundary(
                key: key,
                child: StreamlineButton.primary(
                  onPressed: live ? () {} : null,
                  child: const Text('Save changes'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        const scale = 3.0;
        final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
        final legend = tester.getRect(
          find.byWidgetPredicate(
            (w) =>
                w is RichText &&
                w.text.toPlainText().toLowerCase() == 'save changes',
          ),
        );
        final origin = tester.getTopLeft(find.byKey(key));
        final (bytes, width) = (await tester.runAsync(() async {
          final image = await box.toImage(pixelRatio: scale);
          final data = await image.toByteData();
          final w = image.width;
          image.dispose();
          return (data!, w);
        }))!;
        double at(Offset p) {
          final x = ((p.dx - origin.dx) * scale).round();
          final y = ((p.dy - origin.dy) * scale).round();
          final i = (y * width + x) * 4;
          return _lum(
            bytes.getUint8(i),
            bytes.getUint8(i + 1),
            bytes.getUint8(i + 2),
          );
        }

        // The face beside the legend, at its middle height.
        final face = at(Offset(legend.left - 6, legend.center.dy));
        // The legend's ink: of its pixels, the one furthest from the face.
        var ink = face;
        for (var y = legend.top; y < legend.bottom; y += 1 / scale) {
          for (var x = legend.left; x < legend.right; x += 1 / scale) {
            final l = at(Offset(x, y));
            if ((l - face).abs() > (ink - face).abs()) ink = l;
          }
        }
        final ratio =
            (math.max(ink, face) + 0.05) / (math.min(ink, face) + 0.05);
        if (live) {
          expect(ratio, greaterThanOrEqualTo(4.5));
        } else {
          expect(ratio, lessThanOrEqualTo(3));
        }
      });
    }
  }
}
