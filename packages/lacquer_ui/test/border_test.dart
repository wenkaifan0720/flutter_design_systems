// The border prototype's proofs: a small part's trim stays in a band at its
// rim, clear of where its words stand.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

// ignore: implementation_imports
// ignore: implementation_imports

// How far in from its part's own outline a point lies: a rectangle's edges,
// a row's top and bottom, a disc's rim, a capsule's rim.
int _depth(LacquerTrimShape shape, double x, double y, int w, int h) {
  switch (shape) {
    case LacquerTrimShape.rules:
      return math.min(y, h - y).floor();
    case LacquerTrimShape.circle:
      final rad = math.min(w, h) / 2;
      return (rad - (Offset(x, y) - Offset(w / 2, h / 2)).distance).floor();
    case LacquerTrimShape.capsule:
      final rad = h / 2;
      final cx = x.clamp(rad, w - rad);
      return (rad - (Offset(x, y) - Offset(cx, rad)).distance).floor();
    case _:
      return [x, y, w - x, h - y].reduce(math.min).floor();
  }
}

void main() {
  // Each trim at the size its part has: its deepest mark stands no more
  // than seven in from the rim, so words, which stand further in, are
  // never under it.
  final parts = <(String, LacquerTrimShape, Size)>[
    ('button', LacquerTrimShape.filet, const Size(120, 40)),
    ('wide button', LacquerTrimShape.filet, const Size(320, 48)),
    ('field', LacquerTrimShape.brackets, const Size(320, 48)),
    ('checkbox', LacquerTrimShape.pins, const Size(22, 22)),
    ('menu', LacquerTrimShape.brackets, const Size(240, 160)),
    ('chip', LacquerTrimShape.pins, const Size(88, 32)),
    ('radio', LacquerTrimShape.circle, const Size(22, 22)),
    ('switch', LacquerTrimShape.capsule, const Size(52, 30)),
    ('row', LacquerTrimShape.rules, const Size(360, 56)),
    ('tab', LacquerTrimShape.arch, const Size(96, 34)),
  ];
  for (final MapEntry(key: name, value: level) in LacquerTrim.presets.entries) {
    for (final (what, shape, size) in parts) {
      testWidgets('$name trim on a $what keeps to its rim', (tester) async {
        final recorder = ui.PictureRecorder();
        lacquerPaintTrim(
          Canvas(recorder),
          Offset.zero & size,
          level,
          const Color(0xFFFFFFFF),
          shape: shape,
        );
        final picture = recorder.endRecording();
        final image = picture.toImageSync(
          size.width.ceil(),
          size.height.ceil(),
        );
        picture.dispose();
        final bytes = (await tester.runAsync(
          () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
        ))!;
        final w = image.width, h = image.height;
        image.dispose();
        var deepest = 0, marks = 0;
        for (var y = 0; y < h; y++) {
          for (var x = 0; x < w; x++) {
            if (bytes.getUint8(4 * (y * w + x) + 3) < 26) continue;
            marks++;
            final depth = _depth(shape, x + 0.5, y + 0.5, w, h);
            deepest = math.max(deepest, depth);
          }
        }
        // ignore: avoid_print
        print('TRIM $name $what deepest $deepest marks $marks');
        // None draws nothing; the others draw and keep to the rim.
        if (level == LacquerTrim.none) {
          expect(marks, 0);
        } else {
          expect(marks, greaterThan(0));
        }
        expect(deepest, lessThanOrEqualTo(7));
      });
    }
  }
}
