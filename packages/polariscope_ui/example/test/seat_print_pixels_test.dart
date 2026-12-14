// A pin's fringes and a print's fringes, measured off the pixels. A pin
// seated in the plastic (a slider's or a switch's) stands in rings that end
// in a thin first-order rim, never a glow. A dark print pressed by day
// keeps its bands' hue though they stay deep enough for its words: the
// fringes lit on the ink in their own colours, not greys and olives.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

final _root = GlobalKey();
const _dpr = 2.0;

class _Shot {
  _Shot(this.origin, this.w, this.h, this.rgba);
  final Offset origin;
  final int w;
  final int h;
  final Uint8List rgba;

  int _i(Offset p) {
    final x = ((p.dx - origin.dx) * _dpr).floor().clamp(0, w - 1);
    final y = ((p.dy - origin.dy) * _dpr).floor().clamp(0, h - 1);
    return (y * w + x) * 4;
  }

  /// Relative luminance at [p] (logical).
  double l(Offset p) {
    final i = _i(p);
    double lin(int c) => math.pow(c / 255, 2.2).toDouble();
    return 0.2126 * lin(rgba[i]) +
        0.7152 * lin(rgba[i + 1]) +
        0.0722 * lin(rgba[i + 2]);
  }

  /// Chroma at [p]: the spread of its sRGB channels, 0 to 255.
  int chroma(Offset p) {
    final i = _i(p);
    final c = [rgba[i], rgba[i + 1], rgba[i + 2]];
    return c.reduce(math.max) - c.reduce(math.min);
  }
}

Future<_Shot> _grab(WidgetTester tester, Rect r) async {
  final layer =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(_root)).debugLayer!
          as OffsetLayer;
  final image = (await tester.runAsync(
    () => layer.toImage(r, pixelRatio: _dpr),
  ))!;
  final data = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final out = _Shot(
    r.topLeft,
    image.width,
    image.height,
    data.buffer.asUint8List(),
  );
  image.dispose();
  return out;
}

void main() {
  for (final brightness in Brightness.values) {
    final field = brightness == Brightness.dark ? 'night' : 'day';
    testWidgets('a seated pin ends in a thin rim by $field', (tester) async {
      expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
      tester.view
        ..physicalSize = const Size(600, 300)
        ..devicePixelRatio = _dpr;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _root,
          child: PolariscopeApp(
            brightness: brightness,
            home: Center(
              child: PolariscopeSwitch(value: true, onChanged: (_) {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // The switch's thumb is a pin of 11 seated at 15 from its end (52 by
      // 30): out from the pin's edge toward the far end, along the middle.
      final box = tester.getRect(find.byType(PolariscopeSwitch));
      final track = Rect.fromCenter(center: box.center, width: 52, height: 30);
      final pin = Offset(track.right - 15, track.center.dy);
      final shot = await _grab(tester, track);
      final ground = shot.l(Offset(track.left + 12, track.center.dy));
      // Where the light last turns (its first order's peak) and where it
      // meets the ground.
      var extent = 0.0;
      var lastTurn = 0.0;
      var dir = 0;
      var pivot = shot.l(pin - const Offset(11.5, 0));
      var pivotAt = 0.0;
      const step = 0.03;
      for (var s = 0.25; s <= 12; s += 0.25) {
        final v = shot.l(pin - Offset(11.5 + s, 0));
        if ((v - ground).abs() > step) extent = s;
        if (dir >= 0 && v < pivot - step) {
          if (dir > 0) lastTurn = pivotAt;
          dir = -1;
          pivot = v;
          pivotAt = s;
        } else if (dir <= 0 && v > pivot + step) {
          if (dir < 0) lastTurn = pivotAt;
          dir = 1;
          pivot = v;
          pivotAt = s;
        } else if ((dir > 0 && v > pivot) || (dir < 0 && v < pivot)) {
          pivot = v;
          pivotAt = s;
        }
      }
      // It ends 9 px out, its rings reaching 0.8 of the pin's radius, its
      // first order 5.75 px wide; the old Gaussian trailed 11.5 px out, its
      // first order 7.75 px wide.
      expect(
        extent,
        lessThan(10),
        reason: '$field: the field trails $extent px',
      );
      expect(
        extent - lastTurn,
        lessThan(6.5),
        reason: '$field: a first-order tail ${extent - lastTurn} px wide',
      );
    });

    testWidgets('a dark print keeps its bands\' hue under a press by $field', (
      tester,
    ) async {
      expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
      tester.view
        ..physicalSize = const Size(900, 400)
        ..devicePixelRatio = _dpr;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _root,
          child: PolariscopeApp(
            brightness: brightness,
            home: Center(
              child: SizedBox(
                width: 400,
                child: PolariscopeListGroup(
                  children: [
                    PolariscopeListTile(
                      title: const Text('Inbox'),
                      selected: true,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final row = tester.getRect(find.byType(PolariscopeListTile));
      final at = Offset(row.right - 120, row.center.dy);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(at);
      await mouse.down(at);
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      final shot = await _grab(
        tester,
        Rect.fromCenter(center: at, width: 40, height: 40),
      );
      var most = 0;
      var light = 0.0;
      for (var y = -12.0; y <= 12; y += 0.5) {
        for (var x = -12.0; x <= 12; x += 0.5) {
          if (x * x + y * y > 144) continue;
          final p = at + Offset(x, y);
          most = math.max(most, shot.chroma(p));
          light = math.max(light, shot.l(p));
        }
      }
      if (brightness == Brightness.light) {
        // Deep enough for its words (5.5:1, its softer ones too), and still
        // a colour: the fringes lit on the ink peak at a chroma of 158;
        // without their hue brought up, about 109.
        expect(light, lessThan(0.085), reason: 'day: the print lit to $light');
        expect(most, greaterThanOrEqualTo(150), reason: 'day: chroma $most');
      } else {
        expect(most, greaterThanOrEqualTo(200), reason: 'night: chroma $most');
      }
    });
  }
}
