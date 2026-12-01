// Lines inside an app's rounded outline run concentric with it: a card's
// strings, a button's filet and a field's équerres keep the same distance
// from the edge across a corner as along a side (inner radius = the
// outline's less the inset). Measured on the pixels at twice the size, by
// day and by night, left to right and right to left.
library;

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

import 'law_support.dart';

const double _dpr = 2;

WidgetStateProperty<T> _all<T>(T v) => WidgetStatePropertyAll<T>(v);

// The colour at [p] (logical), bilinear between pixels.
Color _sample(Shot shot, Offset p) {
  final x = p.dx * _dpr - 0.5, y = p.dy * _dpr - 0.5;
  final x0 = x.floor(), y0 = y.floor();
  final fx = x - x0, fy = y - y0;
  Color at(int i, int j) =>
      shot.at(i.clamp(0, shot.width - 1), j.clamp(0, shot.height - 1));
  final c00 = at(x0, y0), c10 = at(x0 + 1, y0);
  final c01 = at(x0, y0 + 1), c11 = at(x0 + 1, y0 + 1);
  return Color.lerp(Color.lerp(c00, c10, fx), Color.lerp(c01, c11, fx), fy)!;
}

// The centre of each line along a scan: [at] gives the point [d] in from
// the outline; a line is where the colour comes near [line] (the metal).
List<double> _lines(
  Shot shot,
  Offset Function(double d) at,
  Color line,
  Color fill,
  double depth,
) {
  final far = deltaE(fill, line);
  final runs = <double>[];
  var sum = 0.0, weighted = 0.0;
  for (var d = -1.0; d <= depth; d += 0.125) {
    final w = (1 - deltaE(_sample(shot, at(d)), line) / far).clamp(0.0, 1.0);
    if (w > 0.25) {
      sum += w;
      weighted += w * d;
    } else if (sum > 0) {
      runs.add(weighted / sum);
      sum = weighted = 0;
    }
  }
  if (sum > 0) runs.add(weighted / sum);
  return runs;
}

// The lines in from [part]'s top edge (just past its corner's curve) and
// in from its top-left corner along the diagonal, each from the outline.
(List<double>, List<double>) _scan(
  Shot shot,
  Rect part,
  double radius,
  Color line,
  double depth,
) {
  final fill = _sample(shot, part.topLeft + Offset(radius + 2, depth + 1));
  final edge = _lines(
    shot,
    (d) => part.topLeft + Offset(radius + 2, d),
    line,
    fill,
    depth,
  );
  final t0 = radius * (math.sqrt2 - 1);
  final diagonal = _lines(
    shot,
    (d) => part.topLeft + const Offset(1, 1) * ((t0 + d) / math.sqrt2),
    line,
    fill,
    depth,
  );
  return (edge, diagonal);
}

void _concentric(List<double> edge, List<double> diagonal, String what) {
  expect(edge, isNotEmpty, reason: '$what: no line along the side');
  expect(
    diagonal.length,
    edge.length,
    reason: '$what: lines along the side $edge, across the corner $diagonal',
  );
  for (var k = 0; k < edge.length; k++) {
    expect(
      (diagonal[k] - edge[k]).abs(),
      lessThan(0.45),
      reason:
          '$what: line $k is ${edge[k].toStringAsFixed(2)} in along the side, '
          '${diagonal[k].toStringAsFixed(2)} across the corner',
    );
  }
}

Finder _painted(String painter) => find.byWidgetPredicate(
  (w) => w is CustomPaint && w.painter?.runtimeType.toString() == painter,
);

void main() {
  setUpAll(loadLacquerFonts);

  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets('an app radius keeps the inner lines concentric '
          '(${brightness.name}, ${direction.name})', (tester) async {
        tester.view.physicalSize = const Size(480, 520) * _dpr;
        tester.view.devicePixelRatio = _dpr;
        addTearDown(tester.view.reset);
        final theme = brightness == Brightness.light
            ? LacquerThemeData.light()
            : LacquerThemeData.dark();
        await tester.pumpWidget(
          LacquerApp(
            debugShowCheckedModeBanner: false,
            theme: LacquerThemeData.light(),
            darkTheme: LacquerThemeData.dark(),
            brightness: brightness,
            home: Directionality(
              textDirection: direction,
              child: LacquerScreen(
                scroll: false,
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LacquerCard(
                      style: LacquerStyle(
                        shape: _all(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                      ),
                      child: const SizedBox(width: 280, height: 120),
                    ),
                    const SizedBox(height: 24),
                    LacquerButton(
                      style: LacquerStyle(
                        borderRadius: _all(BorderRadius.circular(16)),
                      ),
                      onPressed: () {},
                      child: const Text('Save'),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: 280,
                      child: LacquerTextField(
                        labelText: 'Title',
                        style: LacquerStyle(
                          borderRadius: _all(BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        final shot = await shoot(tester);
        final metal = theme.colors.metal;

        final card = rectOf(tester, find.byType(LacquerCard));
        final (cardEdge, cardCorner) = _scan(shot, card, 24, metal, 12);
        _concentric(cardEdge, cardCorner, 'card');
        // Its two strings: the outer on the edge, the inner within.
        expect(cardEdge, hasLength(2));

        final plate = rectOf(
          tester,
          find.descendant(
            of: find.byType(LacquerButton),
            matching: _painted('LacquerPlatePainter'),
          ),
        );
        final (buttonEdge, buttonCorner) = _scan(shot, plate, 16, metal, 9);
        _concentric(buttonEdge, buttonCorner, 'button');

        final well = rectOf(tester, _painted('_WellPainter'));
        final (fieldEdge, fieldCorner) = _scan(shot, well, 16, metal, 9);
        _concentric(fieldEdge, fieldCorner, 'field');
      });
    }
  }
}
