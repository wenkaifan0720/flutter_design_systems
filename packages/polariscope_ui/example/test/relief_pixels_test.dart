// Words relieved to their plastic, measured off the pixels. A field's words,
// typed or shown, are relieved like a key's: a press at them leaves the
// plastic round each letter plain. A dark print's halo comes in with a
// press: under a hover's soft load the ink takes the load up to its letters,
// with no band of unloaded ink round them; a light print keeps its halo.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

// The pane a field's text shows through (the package keeps the class to
// itself).
final Finder _fieldWindow = find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == 'FieldWindow',
);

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

  (int, int) px(Offset p) => (
    ((p.dx - origin.dx) * _dpr).floor().clamp(0, w - 1),
    ((p.dy - origin.dy) * _dpr).floor().clamp(0, h - 1),
  );

  Offset at(int x, int y) =>
      origin + Offset((x + 0.5) / _dpr, (y + 0.5) / _dpr);

  /// Relative luminance of the device pixel ([x], [y]).
  double l(int x, int y) {
    final i = (y * w + x) * 4;
    double lin(int c) => math.pow(c / 255, 2.2).toDouble();
    return 0.2126 * lin(rgba[i]) +
        0.7152 * lin(rgba[i + 1]) +
        0.0722 * lin(rgba[i + 2]);
  }

  /// The spread of the device pixel's sRGB channels, 0 to 255.
  int chroma(int x, int y) {
    final i = (y * w + x) * 4;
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

/// The device pixels further than [from] but within [reach] device pixels
/// of a pixel of [ink] in [box], and those further than [inner] but within
/// [outer]: two rings round the ink, the first past its antialiased edge.
(List<(int, int)>, List<(int, int)>) _rings(
  _Shot s,
  Rect box,
  bool Function(int x, int y) ink, {
  double from = 1.5,
  required int reach,
  required int inner,
  required int outer,
}) {
  final (x0, y0) = s.px(box.topLeft);
  final (x1, y1) = s.px(box.bottomRight);
  final inked = <(int, int)>{
    for (var y = y0; y <= y1; y++)
      for (var x = x0; x <= x1; x++)
        if (ink(x, y)) (x, y),
  };
  final near = <(int, int)>[];
  final far = <(int, int)>[];
  for (var y = y0; y <= y1; y++) {
    for (var x = x0; x <= x1; x++) {
      if (inked.contains((x, y))) continue;
      var d = 1 << 20;
      for (final (ix, iy) in inked) {
        final dd = (ix - x) * (ix - x) + (iy - y) * (iy - y);
        if (dd < d) d = dd;
      }
      if (d > from * from && d <= reach * reach) {
        near.add((x, y));
      } else if (d > inner * inner && d <= outer * outer) {
        far.add((x, y));
      }
    }
  }
  return (near, far);
}

void main() {
  for (final brightness in Brightness.values) {
    final field = brightness == Brightness.dark ? 'night' : 'day';

    for (final (kind, build)
        in <(String, Widget Function(TextEditingController))>[
          ('typed', (text) => PolariscopeTextField(controller: text)),
          (
            'picked',
            (_) => PolariscopeDateTimePicker(
              value: DateTime(2026, 11, 12, 9),
              onChanged: (_) {},
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
            ),
          ),
        ]) {
      testWidgets('a field\'s $kind words are relieved under a press '
          'by $field', (tester) async {
        final text = TextEditingController(text: 'Northwind studio');
        addTearDown(text.dispose);
        await _host(tester, brightness, build(text));
        final rect = tester.getRect(_fieldWindow);
        final words = Rect.fromLTWH(rect.left + 12, rect.top + 8, 120, 30);
        final rest = await _grab(tester, words);
        final face = (await _grab(
          tester,
          Rect.fromLTWH(rect.right - 40, rect.center.dy, 4, 4),
        )).l(2, 2);
        final m = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await m.addPointer(location: Offset.zero);
        final at = Offset(rect.left + 60, rect.center.dy);
        await m.moveTo(at);
        await _frames(tester);
        await m.down(at);
        await _frames(tester);
        final pressed = await _grab(tester, words);
        // The face where the press does not reach, under the same focus.
        final calm = (await _grab(
          tester,
          Rect.fromLTWH(rect.right - 40, rect.center.dy, 4, 4),
        )).l(2, 2);
        await m.up();
        await m.removePointer();
        await tester.pumpAndSettle();

        // Round each letter of the words near the press (within 14 px),
        // the plastic stays as plain as the calm face; a little further out
        // the press shows.
        final (near, far) = _rings(
          rest,
          words,
          (x, y) => (rest.l(x, y) - face).abs() > 0.2,
          reach: 3,
          inner: 8,
          outer: 12,
        );
        bool close((int, int) p) => (rest.at(p.$1, p.$2) - at).distance < 14;
        final ringed = near.where(close).toList();
        final beyond = far.where(close).toList();
        expect(ringed.length, greaterThan(40), reason: '$field: $kind words');
        final plain = ringed
            .where(
              (p) =>
                  (pressed.l(p.$1, p.$2) - calm).abs() < 0.05 &&
                  pressed.chroma(p.$1, p.$2) < 40,
            )
            .length;
        expect(
          plain / ringed.length,
          greaterThan(0.85),
          reason: '$field: $kind words, plastic round the letters',
        );
        expect(
          beyond.any((p) => (pressed.l(p.$1, p.$2) - calm).abs() > 0.1),
          isTrue,
          reason: '$field: the press shows past the letters',
        );
      });
    }

    testWidgets('a print hovered by $field: no band round its glyph', (
      tester,
    ) async {
      await _host(
        tester,
        brightness,
        Row(
          children: [
            PolariscopeCheckbox(value: null, tristate: true, onChanged: (_) {}),
            const SizedBox(width: 24),
            PolariscopeCheckbox(value: true, onChanged: (_) {}),
          ],
        ),
      );
      final boxes = find.byType(PolariscopeCheckbox);
      final m = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await m.addPointer(location: Offset.zero);
      for (var i = 0; i < 2; i++) {
        final box = tester.getRect(boxes.at(i));
        await m.moveTo(box.center + const Offset(3, 3));
        await _frames(tester);
        // The ink's middle, clear of its margin and the part's edge.
        final ink = Rect.fromCenter(center: box.center, width: 12, height: 12);
        final s = await _grab(tester, ink);
        final glyph = brightness == Brightness.dark
            ? (int x, int y) => s.l(x, y) < 0.15
            : (int x, int y) => s.l(x, y) > 0.45;
        final (near, far) = _rings(s, ink, glyph, reach: 3, inner: 5, outer: 8);
        double mean(List<(int, int)> ps) =>
            ps.map((p) => s.l(p.$1, p.$2)).reduce((a, b) => a + b) / ps.length;
        final band = mean(near);
        final out = mean(far);
        final what = i == 0 ? 'a dash' : 'a tick';
        if (brightness == Brightness.light) {
          // A dark print: the soft load lightens the ink up to the glyph.
          expect(
            band,
            greaterThan(out - 0.02),
            reason: 'day: $what, ink round it ($band) against out ($out)',
          );
        } else {
          // A light print keeps its halo: the ink round the glyph stays as
          // it was while the load darkens it further out.
          expect(
            band,
            greaterThan(out + 0.02),
            reason: 'night: $what, halo ($band) against out ($out)',
          );
        }
      }
      await m.removePointer();
    });
  }
}
