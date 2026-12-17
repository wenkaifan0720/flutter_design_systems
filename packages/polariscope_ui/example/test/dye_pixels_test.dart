// On dyed resin all light passes the dye, so a press's fringes come in the
// dye's own shades: they stay in the hue of the dyed ink at rest, by night
// and by day. Measured off the pixels of a switch that is on, pressed, under
// an amber and a blue dye; clear plastic, pressed the same way, shows the
// whole spectrum.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

final _root = GlobalKey();
const _dpr = 2.0;

/// The colours in [r] (logical, on screen), 0 to 1.
Future<List<(double, double, double)>> _pixels(
  WidgetTester tester,
  Rect r,
) async {
  final boundary =
      _root.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final out = <(double, double, double)>[];
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _dpr);
    final data = (await image.toByteData())!;
    for (var y = (r.top * _dpr).round(); y < (r.bottom * _dpr).round(); y++) {
      for (var x = (r.left * _dpr).round(); x < (r.right * _dpr).round(); x++) {
        final i = (y * image.width + x) * 4;
        out.add((
          data.getUint8(i) / 255,
          data.getUint8(i + 1) / 255,
          data.getUint8(i + 2) / 255,
        ));
      }
    }
    image.dispose();
  });
  return out;
}

double _chroma((double, double, double) c) =>
    math.max(c.$1, math.max(c.$2, c.$3)) -
    math.min(c.$1, math.min(c.$2, c.$3));

/// The hue of [c] in degrees, 0 to 360.
double _hue((double, double, double) c) {
  final (r, g, b) = c;
  final hi = math.max(r, math.max(g, b));
  final d = _chroma(c);
  if (d == 0) return 0;
  final h = hi == r
      ? (g - b) / d % 6
      : hi == g
      ? (b - r) / d + 2
      : (r - g) / d + 4;
  return h * 60;
}

void main() {
  final dyes = {
    'amber': PolariscopeDye.amber,
    'blue': PolariscopeDye.blue,
    'clear': PolariscopeDye.clear,
  };
  for (final brightness in Brightness.values) {
    final field = brightness == Brightness.dark ? 'night' : 'day';
    for (final MapEntry(key: name, value: dye) in dyes.entries) {
      testWidgets('a pressed switch on $name resin, by $field', (tester) async {
        expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
        tester.view
          ..physicalSize = const Size(800, 400)
          ..devicePixelRatio = _dpr;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          RepaintBoundary(
            key: _root,
            child: PolariscopeApp(
              brightness: brightness,
              theme: PolariscopeThemeData.day(dye: dye),
              darkTheme: PolariscopeThemeData.night(dye: dye),
              home: Center(
                child: PolariscopeSwitch(value: true, onChanged: (_) {}),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));
        final sw = tester.getRect(find.byType(PolariscopeSwitch));
        // On the track, clear of the pin at its other end.
        final at = Offset(sw.left + sw.width * 0.3, sw.center.dy);
        final region = Rect.fromCenter(center: at, width: 16, height: 16);
        final rest = await _pixels(tester, region);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(at);
        await mouse.down(at);
        for (var i = 0; i < 25; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        final pressed = await _pixels(tester, region);
        await mouse.up();
        await tester.pumpAndSettle();

        // The press shows.
        var change = 0.0;
        for (var i = 0; i < rest.length; i++) {
          final (a, b) = (rest[i], pressed[i]);
          change = math.max(
            change,
            math.max(
              (a.$1 - b.$1).abs(),
              math.max((a.$2 - b.$2).abs(), (a.$3 - b.$3).abs()),
            ),
          );
        }
        expect(change, greaterThan(0.1), reason: '$name $field: no press');

        final coloured = [
          for (final c in pressed)
            if (_chroma(c) > 0.08) _hue(c),
        ];
        if (dye.isClear) {
          // Every light: the fringes run through most of the hues.
          final sectors = {for (final h in coloured) h ~/ 60};
          expect(sectors.length, greaterThanOrEqualTo(4), reason: field);
        } else {
          // The dye's light alone: every fringe in the hue of the ink at rest.
          final sorted = [...rest]..sort((a, b) => _hue(a).compareTo(_hue(b)));
          final ink = _hue(sorted[sorted.length ~/ 2]);
          expect(coloured, isNotEmpty, reason: '$name $field');
          for (final h in coloured) {
            final off = ((h - ink + 540) % 360 - 180).abs();
            expect(
              off,
              lessThan(20),
              reason:
                  '$name $field: a fringe at ${h.round()} degrees, the ink at '
                  '${ink.round()}',
            );
          }
        }
      });
    }
  }
}
