// A resting mouse loads the plastic softly: the pixels it changes on a key,
// a printed key and a list row, by night and day, against those its design
// was tuned on. The largest
// luminance change round the pointer, the mean change within 14 px of it,
// how far out the change still exceeds 0.02, and on a printed key how much
// colour it adds: a press's vivid bands never show under a resting mouse.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

final _root = GlobalKey();
const _dpr = 2.0;

class _Image {
  _Image(this.origin, this.w, this.h, this.l, this.c);
  final Offset origin;
  final int w;
  final int h;
  final Float64List l;
  final Float64List c;

  int _i(Offset p) {
    final x = ((p.dx - origin.dx) * _dpr).floor().clamp(0, w - 1);
    final y = ((p.dy - origin.dy) * _dpr).floor().clamp(0, h - 1);
    return y * w + x;
  }

  double at(Offset p) => l[_i(p)];
  double chroma(Offset p) => c[_i(p)];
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
  final c = Float64List(px.length ~/ 4);
  for (var i = 0; i < l.length; i++) {
    final r = px[i * 4], g = px[i * 4 + 1], b = px[i * 4 + 2];
    l[i] = 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b);
    c[i] = (math.max(r, math.max(g, b)) - math.min(r, math.min(g, b)))
        .toDouble();
  }
  final out = _Image(r.topLeft, image.width, image.height, l, c);
  image.dispose();
  return out;
}

/// Measured on the build the resting load was tuned on: the largest luminance change, the
/// mean change within 14 px (a row's is left out: its load now keeps inside
/// the row's own plastic, where it spread over the whole list then), the
/// colour a printed key may gain (52 then by night, 244 under a press's
/// vivid bands), and the reach.
const _then = <String, (double, double?, double?, double)>{
  'key night': (0.976, 0.3054, null, 37.0),
  'printed key night': (0.509, 0.1771, 90, 44.7),
  'row night': (0.718, null, null, 30.7),
  'key day': (0.807, 0.2415, null, 31.0),
  'printed key day': (0.322, 0.0394, 90, 44.3),
  'row day': (0.696, null, null, 30.2),
};

void main() {
  final cases = <String, (Widget, Finder)>{
    'key': (
      PolariscopeButton(onPressed: () {}, child: const Text('Save entry')),
      find.text('Save entry'),
    ),
    'printed key': (
      PolariscopeButton.primary(
        onPressed: () {},
        child: const Text('Add entry'),
      ),
      find.text('Add entry'),
    ),
    'row': (
      SizedBox(
        width: 400,
        child: PolariscopeListGroup(
          children: [
            PolariscopeListTile(title: const Text('Inbox'), onTap: () {}),
            PolariscopeListTile(title: const Text('Later'), onTap: () {}),
          ],
        ),
      ),
      find.text('Later'),
    ),
  };
  for (final brightness in Brightness.values) {
    final field = brightness == Brightness.dark ? 'night' : 'day';
    for (final MapEntry(key: name, value: (widget, target)) in cases.entries) {
      testWidgets('a resting mouse on a $name, by $field', (tester) async {
        expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
        tester.view
          ..physicalSize = const Size(900, 500)
          ..devicePixelRatio = _dpr;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          RepaintBoundary(
            key: _root,
            child: PolariscopeApp(
              brightness: brightness,
              home: Center(child: widget),
            ),
          ),
        );
        final words = tester.getRect(target);
        // Past the words' end, where blocks without the fonts do not lie.
        final at = Offset(words.right + 10, words.center.dy);
        final region = Rect.fromCircle(center: at, radius: 40);
        final rest = await _grab(tester, region);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(at);
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        final hover = await _grab(tester, region);
        var maxD = 0.0, sum = 0.0, n = 0, maxC = 0.0, reach = 0.0;
        for (var dy = -40.0; dy <= 40; dy += 0.5) {
          for (var dx = -40.0; dx <= 40; dx += 0.5) {
            final p = at + Offset(dx, dy);
            final d = (hover.at(p) - rest.at(p)).abs();
            final r = math.sqrt(dx * dx + dy * dy);
            if (d > maxD) maxD = d;
            if (d > 0.02 && r > reach) reach = r;
            final dc = hover.chroma(p) - rest.chroma(p);
            if (dc > maxC) maxC = dc;
            if (r <= 14) {
              sum += d;
              n++;
            }
          }
        }
        final (dl, mean, chroma, out) = _then['$name $field']!;
        expect(maxD, closeTo(dl, 0.05), reason: '$name $field: largest change');
        if (mean != null) {
          expect(
            sum / n,
            closeTo(mean, mean * 0.1),
            reason: '$name $field: mean change within 14 px',
          );
        }
        expect(reach, closeTo(out, 3), reason: '$name $field: its reach');
        if (chroma != null) {
          expect(maxC, lessThanOrEqualTo(chroma), reason: '$name $field');
        }
      });
    }
  }
}
