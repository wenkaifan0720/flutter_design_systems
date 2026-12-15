// The user's shot: the rail's selected place in its plate. All measured off
// the pixels, by night and by day: the plate's outline corner, the gap in to
// the selected place's ink, and the ink's corner, which must be the plate's
// less the gap (concentric).
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

final _root = GlobalKey();
const _dpr = 2.0;

class _Image {
  _Image(this.w, this.h, this.l);
  final int w;
  final int h;
  final Float64List l;

  double _px(int x, int y) => l[y.clamp(0, h - 1) * w + x.clamp(0, w - 1)];

  /// The luminance at [p] (logical), between pixel centres.
  double at(Offset p) {
    final x = p.dx * _dpr - 0.5;
    final y = p.dy * _dpr - 0.5;
    final x0 = x.floor();
    final y0 = y.floor();
    final fx = x - x0;
    final fy = y - y0;
    final a = _px(x0, y0) * (1 - fx) + _px(x0 + 1, y0) * fx;
    final b = _px(x0, y0 + 1) * (1 - fx) + _px(x0 + 1, y0 + 1) * fx;
    return a * (1 - fy) + b * fy;
  }

  /// How far (logical px) a ray from [from] in [dir] runs before its
  /// luminance first crosses [level].
  double cross(Offset from, Offset dir, double level, double max) {
    const step = 1 / 16;
    var prev = at(from) - level;
    for (var s = step; s < max; s += step) {
      final v = at(from + dir * s) - level;
      if (prev * v <= 0 && prev != v) return s - step * v / (v - prev);
      prev = v;
    }
    return double.nan;
  }
}

Future<_Image> _grab(WidgetTester tester, Rect r) async {
  final layer =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(_root)).debugLayer!
          as OffsetLayer;
  final image = (await tester.runAsync(
    () => layer.toImage(r, pixelRatio: _dpr),
  ))!;
  final data = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final px = data.buffer.asUint8List();
  double lin(int c) => math.pow(c / 255, 2.2).toDouble();
  final l = Float64List(px.length ~/ 4);
  for (var i = 0; i < l.length; i++) {
    l[i] =
        0.2126 * lin(px[i * 4]) +
        0.7152 * lin(px[i * 4 + 1]) +
        0.0722 * lin(px[i * 4 + 2]);
  }
  final out = _Image(image.width, image.height, l);
  image.dispose();
  return out;
}

void main() {
  for (final brightness in Brightness.values) {
    final field = brightness == Brightness.dark ? 'night' : 'day';
    testWidgets('the rail\'s selected place is concentric by $field', (
      tester,
    ) async {
      expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
      tester.view
        ..physicalSize = const Size(600, 500)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _root,
          child: PolariscopeApp(
            brightness: brightness,
            home: Padding(
              padding: const EdgeInsets.all(40),
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 240,
                  height: 300,
                  child: PolariscopeNavigationRail(
                    extended: true,
                    destinations: const [
                      PolariscopeDestination(
                        icon: PolariscopeIcon(PolariscopeIcons.sun),
                        label: 'Today',
                      ),
                      PolariscopeDestination(
                        icon: PolariscopeIcon(PolariscopeIcons.sun),
                        label: 'Tasks',
                      ),
                    ],
                    selectedIndex: 0,
                    onDestinationSelected: (_) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      // The rail's top start corner and round it.
      final rail = tester.getRect(find.byType(PolariscopeNavigationRail));
      final img = await _grab(
        tester,
        Rect.fromLTWH(rail.left - 10, rail.top - 10, 120, 90),
      );
      const s2 = math.sqrt2;
      const diag = Offset(1 / s2, 1 / s2);
      // The plate's outline: where the step off the uniform stage is half
      // done, on its two straight edges and on its corner's diagonal.
      final stage = img.at(const Offset(2, 2));
      final coarse = img.cross(
        const Offset(90, 0),
        const Offset(0, 1),
        stage + (stage < 0.5 ? 0.02 : -0.02),
        60,
      );
      final peak = img.at(Offset(90, coarse + 0.75));
      final edge = (stage + peak) / 2;
      final pTop = img.cross(const Offset(90, 0), const Offset(0, 1), edge, 60);
      final pStart = img.cross(
        const Offset(0, 70),
        const Offset(1, 0),
        edge,
        60,
      );
      final pFrom = Offset(pStart - 4, pTop - 4);
      final plateR = (img.cross(pFrom, diag, edge, 40) - 4 * s2) / (s2 - 1);
      // The ink: where the uniform ink first gives way, walking out from
      // inside it to its two straight edges and along its corner's diagonal.
      final plate = img.at(Offset(pStart + 3, pTop + 60));
      final ink = img.at(Offset(pStart + 75, pTop + 12));
      final rim = ink + (plate - ink) * 0.2;
      final iTop =
          pTop +
          12 -
          img.cross(
            Offset(pStart + 75, pTop + 12),
            const Offset(0, -1),
            rim,
            12,
          );
      final iStart =
          pStart +
          11 -
          img.cross(
            Offset(pStart + 11, pTop + 30),
            const Offset(-1, 0),
            rim,
            11,
          );
      final gap = iTop - pTop;
      expect(iStart - pStart, closeTo(gap, 0.5), reason: 'even gap');
      final iFrom = Offset(iStart + 9, iTop + 9);
      final inkR = (9 * s2 - img.cross(iFrom, -diag, rim, 14)) / (s2 - 1);
      expect(
        inkR,
        closeTo(plateR - gap, 0.75),
        reason:
            'ink corner $inkR; the plate\'s $plateR less the gap $gap is '
            '${plateR - gap}',
      );
    });
  }
}
