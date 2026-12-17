// A drag on a slider shows the press's field at the pointer: risen from the
// resting mouse's soft load as the knob is taken, carried along the track
// with the pointer, frame by frame, and easing back to the soft load when
// it lets go. Measured off the pixels: the fringes round the pointer,
// outside the knob's ink and off the slot, against calm plastic along the
// same track.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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

  /// The sRGB channels at [p].
  List<int> rgb(Offset p) {
    final i = _i(p);
    return [rgba[i], rgba[i + 1], rgba[i + 2]];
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

Future<void> _host(WidgetTester tester, Brightness b, Widget child) async {
  expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
  tester.view
    ..physicalSize = const Size(800, 400)
    ..devicePixelRatio = _dpr;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _root,
      child: PolariscopeApp(
        theme: _day,
        darkTheme: _night,
        brightness: b,
        home: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(width: 300, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _frames(WidgetTester tester, [int n = 30]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

// The fringes round [c]: over a ring outside the knob's ink (12 to 15 px
// out) and off the slot, the mean of the largest sRGB channel change against
// the same ring [off] along the track, on calm plastic.
double _fringe(_Shot s, Offset c, double off) {
  var sum = 0.0;
  var n = 0;
  for (var r = 12.0; r <= 15; r += 0.5) {
    for (var a = 0; a < 64; a++) {
      final d = Offset.fromDirection(a * math.pi / 32, r);
      if (d.dy.abs() < 5) continue;
      final x = s.rgb(c + d);
      final y = s.rgb(c + d + Offset(off, 0));
      sum += [for (var i = 0; i < 3; i++) (x[i] - y[i]).abs()].reduce(math.max);
      n++;
    }
  }
  return sum / n;
}

void main() {
  for (final brightness in Brightness.values) {
    final field = brightness == Brightness.dark ? 'night' : 'day';
    final night = brightness == Brightness.dark;

    testWidgets('a slider dragged by its knob shows the press at the pointer '
        'by $field', (tester) async {
      var v = 0.15;
      await _host(
        tester,
        brightness,
        StatefulBuilder(
          builder: (context, set) =>
              PolariscopeSlider(value: v, onChanged: (x) => set(() => v = x)),
        ),
      );
      final box = tester.getRect(find.byType(PolariscopeSlider));
      Offset knob() =>
          Offset(box.left + 16 + (box.width - 32) * v, box.center.dy);
      final area = box.inflate(20);
      // Calm plastic to compare with: well along the track, away from the
      // pointer's field.
      double away(Offset p) => p.dx - box.left < box.width / 2 ? 100 : -100;
      final m = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await m.addPointer(location: Offset.zero);
      var p = knob();
      await m.moveTo(p);
      await _frames(tester, 20);
      final hover = _fringe(await _grab(tester, area), p, away(p));
      await m.down(p);
      // The press takes over two frames, then the drag sets off.
      await _frames(tester, 2);
      for (var k = 0; k < 4; k++) {
        final was = p;
        p += const Offset(30, 0);
        await m.moveTo(p);
        await _frames(tester, 2);
        final s = await _grab(tester, area);
        final at = _fringe(s, p, away(p));
        final behind = _fringe(s, was, away(was));
        expect(
          (knob().dx - p.dx).abs(),
          lessThan(1),
          reason: '$field: the knob is under the pointer',
        );
        // Hover about 31 by night and 3 by day; the press at the pointer
        // 145 to 160 and 88 to 103, 30 px behind it 55 to 65 and 18 to 26.
        expect(
          at,
          greaterThan(night ? 110 : 60),
          reason: '$field, step $k: the press at the pointer (hover $hover)',
        );
        expect(
          at,
          greaterThan(2 * behind),
          reason:
              '$field, step $k: the field moved on with the pointer '
              '($at at it, $behind where it was)',
        );
      }
      await m.up();
      await _frames(tester, 3);
      final letting = _fringe(await _grab(tester, area), p, away(p));
      await _frames(tester, 40);
      final after = _fringe(await _grab(tester, area), p, away(p));
      await m.removePointer();
      expect(
        letting,
        greaterThan(2 * hover + 10),
        reason: '$field: it eases back, never snaps ($letting, hover $hover)',
      );
      expect(
        (after - hover).abs(),
        lessThan(5),
        reason: '$field: back to the resting mouse\'s load ($after, $hover)',
      );
    });
  }
}
