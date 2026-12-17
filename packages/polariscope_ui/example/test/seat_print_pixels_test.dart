// A knob's ink and a print's fringes, measured off the pixels. A knob (a
// switch's, a radio's dot) is ink on the plastic like any print: no rings
// round it, the part's edge its one stressed boundary. A dark print pressed
// by day keeps its bands' hue though they stay deep enough for its words:
// the fringes lit on the ink in their own colours, not greys and olives.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

// What this file pins is the press, the hover and the marks on their own, as
// they were tuned: the bands every piece holds at rest are off.
final _day = PolariscopeThemeData.day(effects: _noBands);
final _night = PolariscopeThemeData.night(effects: _noBands);
const _noBands = PolariscopeEffects(bands: PolariscopeBands.none);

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
    testWidgets('a knob has no rim of its own by $field', (tester) async {
      expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
      tester.view
        ..physicalSize = const Size(600, 300)
        ..devicePixelRatio = _dpr;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _root,
          child: PolariscopeApp(
            theme: _day,
            darkTheme: _night,
            brightness: brightness,
            home: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PolariscopeSwitch(value: true, onChanged: (_) {}),
                  const SizedBox(width: 40),
                  PolariscopeRadio<int>(
                    value: 1,
                    groupValue: 1,
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shot = await _grab(tester, Offset.zero & const Size(300, 150));
      // Out from the ink's edge across its clear plastic, each step as plain
      // as the plastic further out.
      void plain(String what, Offset c, double from, double to) {
        final far = c + Offset(to, 0);
        final step = to > from ? 0.25 : -0.25;
        for (var x = from; (to - x) * step > 0; x += step) {
          final p = c + Offset(x, 0);
          expect(
            (shot.l(p) - shot.l(far)).abs(),
            lessThan(0.03),
            reason: '$field: $what, light $x px out',
          );
          expect(
            shot.chroma(p) - shot.chroma(far),
            lessThan(20),
            reason: '$field: $what, colour $x px out',
          );
        }
      }

      // The switch's knob: 11 across, its centre 15 from the end of a track
      // of 52 by 30; out along the middle toward the far end.
      final box = tester.getRect(find.byType(PolariscopeSwitch));
      final track = Rect.fromCenter(center: box.center, width: 52, height: 30);
      plain('switch', Offset(track.right - 15, track.center.dy), -11.75, -20);
      // The radio's dot: 4.5 across in a disc of 11.
      final dot = tester.getCenter(find.byType(PolariscopeRadio<int>));
      plain('radio', dot, 5.25, 6.5);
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
            theme: _day,
            darkTheme: _night,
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
