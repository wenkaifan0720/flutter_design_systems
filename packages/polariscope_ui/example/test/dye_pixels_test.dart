// On dyed resin all light passes the dye, so a press's fringes come in the
// dye's own colours: no channel brighter than the dye lets through, by night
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

/// The brightest red, green and blue in [r] (logical, on screen).
Future<List<double>> _maxima(WidgetTester tester, Rect r) async {
  final boundary =
      _root.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final top = [0.0, 0.0, 0.0];
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _dpr);
    final data = (await image.toByteData())!;
    for (var y = (r.top * _dpr).round(); y < (r.bottom * _dpr).round(); y++) {
      for (var x = (r.left * _dpr).round(); x < (r.right * _dpr).round(); x++) {
        final i = (y * image.width + x) * 4;
        for (var k = 0; k < 3; k++) {
          top[k] = math.max(top[k], data.getUint8(i + k) / 255);
        }
      }
    }
    image.dispose();
  });
  return top;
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
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(at);
        await mouse.down(at);
        for (var i = 0; i < 25; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        final top = await _maxima(
          tester,
          Rect.fromCenter(center: at, width: 16, height: 16),
        );
        await mouse.up();
        await tester.pumpAndSettle();
        if (dye.isClear) {
          // Every light: the fringes reach high in all three channels.
          expect(top, everyElement(greaterThan(0.85)), reason: 'clear $field');
        } else {
          final d = dye.color!;
          final passes = [d.r, d.g, d.b];
          for (var k = 0; k < 3; k++) {
            expect(
              top[k],
              lessThanOrEqualTo(passes[k] + 0.05),
              reason:
                  '$name $field: channel $k at ${top[k].toStringAsFixed(2)}, '
                  'the dye passes ${passes[k].toStringAsFixed(2)}',
            );
          }
          // The press shows: the fringes reach the dye's brightest light.
          expect(top.reduce(math.max), greaterThan(0.85), reason: name);
        }
      });
    }
  }
}
